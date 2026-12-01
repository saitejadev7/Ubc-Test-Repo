"""Prophet stock forecasting tool for Feature 3 Investment Intelligence.

Safe to import from the API. All output paths are rooted in this file's folder.
"""
from __future__ import annotations
import threading
import json
import os
from datetime import datetime, timedelta
from pathlib import Path
from dateutil.relativedelta import relativedelta
import pandas as pd
import yfinance as yf
from prophet import Prophet

TOOLS_DIR = Path(__file__).resolve().parent
INTENT_DIR = TOOLS_DIR / "Ticker_Storage + Lookup"
INTENT_FILENAME = "intent.json"
OUTPUT_DIR = INTENT_DIR / "Predictions"
VALID_UNITS = ["days", "weeks", "months", "years"]
UNKNOWN = "unknown"
DEFAULT_PROJECTION_MONTHS = 3
HISTORY_YEARS = 5


def load_intent(intent_dir: str | Path = INTENT_DIR, filename: str = INTENT_FILENAME) -> dict:
    path = Path(intent_dir) / filename
    if not path.exists():
        raise FileNotFoundError(f"Could not find '{path}'. Run the intent extraction step first.")
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def resolve_history_window(history_years: int = HISTORY_YEARS):
    end = datetime.now()
    start = end - relativedelta(years=history_years)
    return start.strftime("%Y-%m-%d"), end.strftime("%Y-%m-%d")


def resolve_projection_window(timeframe: dict | None, default_months: int = DEFAULT_PROJECTION_MONTHS):
    today = datetime.now()
    start = today + timedelta(days=1)
    tf = timeframe or {}
    relative, value, unit, explicit_date = tf.get("relative"), tf.get("value"), tf.get("unit"), tf.get("explicit_date")
    if relative is True and isinstance(value, int) and unit in VALID_UNITS:
        if unit == "days": end = today + timedelta(days=value)
        elif unit == "weeks": end = today + timedelta(weeks=value)
        elif unit == "months": end = today + relativedelta(months=value)
        else: end = today + relativedelta(years=value)
    elif relative is False and isinstance(explicit_date, str) and explicit_date not in (UNKNOWN, "", "none", "None"):
        try: end = datetime.strptime(explicit_date, "%Y-%m-%d")
        except ValueError: end = today + relativedelta(months=default_months)
    else:
        end = today + relativedelta(months=default_months)
    if end <= today:
        end = today + relativedelta(months=default_months)
    return start.strftime("%Y-%m-%d"), end.strftime("%Y-%m-%d")


def get_stock_data(ticker: str, start: str, end: str) -> pd.DataFrame:
    data = yf.download(ticker, start=start, end=end, progress=False, auto_adjust=False)
    if data.empty:
        raise ValueError(f"No data returned for ticker '{ticker}'")
    if isinstance(data.columns, pd.MultiIndex):
        data.columns = [col[0] if isinstance(col, tuple) else col for col in data.columns]
    return data.reset_index()


def prepare_prophet_df(data: pd.DataFrame) -> pd.DataFrame:
    if "Date" not in data.columns or "Close" not in data.columns:
        # yfinance can return a date-like index column with different casing.
        date_col = next((c for c in data.columns if str(c).lower() in ("date", "datetime")), None)
        close_col = next((c for c in data.columns if str(c).lower() == "close"), None)
        if date_col is None or close_col is None:
            raise ValueError("Historical data must contain Date and Close columns")
        data = data.rename(columns={date_col: "Date", close_col: "Close"})
    df = data[["Date", "Close"]].copy().rename(columns={"Date": "ds", "Close": "y"})
    df["ds"] = pd.to_datetime(df["ds"], errors="coerce").dt.tz_localize(None)
    df["y"] = pd.to_numeric(df["y"], errors="coerce")
    df = df.dropna(subset=["ds", "y"]).sort_values("ds")
    if len(df) < 30:
        raise ValueError("Not enough historical observations to train the forecast model")
    return df


def train_model(df: pd.DataFrame):
    model = Prophet(daily_seasonality=False, weekly_seasonality=True, yearly_seasonality=True)
    model.fit(df)
    return model


def build_future_df(model, df: pd.DataFrame, projection_start: str, projection_end: str):
    last_hist_date = df["ds"].max()
    target_end = pd.to_datetime(projection_end)
    periods = (target_end - last_hist_date).days
    if periods <= 0:
        raise ValueError("Projection end must be after the last historical observation")
    future = model.make_future_dataframe(periods=periods, freq="D")
    forecast = model.predict(future)
    mask = (forecast["ds"] >= pd.to_datetime(projection_start)) & (forecast["ds"] <= target_end)
    projection = forecast.loc[mask, ["ds", "yhat", "yhat_lower", "yhat_upper"]]
    if projection.empty:
        raise ValueError("The selected projection window contains no forecast points")
    return forecast, projection


def extract_standout_figures(df: pd.DataFrame, projection: pd.DataFrame, ticker: str,
                             projection_start: str, projection_end: str) -> dict:
    last_date = df["ds"].max()
    last_price = float(df.loc[df["ds"] == last_date, "y"].iloc[-1])
    start_row, end_row = projection.iloc[0], projection.iloc[-1]
    max_row, min_row = projection.loc[projection["yhat"].idxmax()], projection.loc[projection["yhat"].idxmin()]
    change = float(end_row["yhat"] - last_price)
    change_pct = (change / last_price * 100) if last_price else 0.0
    return {
        "ticker": ticker, "last_known_date": last_date.strftime("%Y-%m-%d"),
        "last_known_price": round(last_price, 2), "projection_start": projection_start,
        "projection_end": projection_end, "start_price_predicted": round(float(start_row["yhat"]), 2),
        "end_price_predicted": round(float(end_row["yhat"]), 2), "predicted_change": round(change, 2),
        "predicted_change_pct": round(change_pct, 2),
        "max_price": {"date": max_row["ds"].strftime("%Y-%m-%d"), "value": round(float(max_row["yhat"]), 2)},
        "min_price": {"date": min_row["ds"].strftime("%Y-%m-%d"), "value": round(float(min_row["yhat"]), 2)},
        "average_price_predicted": round(float(projection["yhat"].mean()), 2),
        "confidence_interval_at_end": {"lower": round(float(end_row["yhat_lower"]), 2),
                                        "upper": round(float(end_row["yhat_upper"]), 2)},
    }


def save_projection_json(summary: dict, ticker: str, output_dir: str | Path = OUTPUT_DIR) -> str:
    out_dir = Path(output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    path = out_dir / f"{ticker}_projection.json"
    tmp = path.with_suffix(path.suffix + f".{threading.get_ident()}.tmp")
    tmp.write_text(json.dumps(summary, indent=4, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)
    return str(path)


def predict_stock(ticker: str, timeframe: dict | None = None, output_dir: str | Path = OUTPUT_DIR) -> dict:
    """Run one forecast and return the tool's structured summary."""
    hist_start, hist_end = resolve_history_window()
    projection_start, projection_end = resolve_projection_window(timeframe)
    raw = get_stock_data(ticker, hist_start, hist_end)
    prophet_df = prepare_prophet_df(raw)
    model = train_model(prophet_df)
    _, projection = build_future_df(model, prophet_df, projection_start, projection_end)
    summary = extract_standout_figures(prophet_df, projection, ticker, projection_start, projection_end)
    summary["model"] = "prophet"
    summary["projected_years"] = round(max(1, (pd.to_datetime(projection_end) - pd.to_datetime(projection_start)).days) / 365.25, 3)
    summary["projected_price"] = summary["end_price_predicted"]
    summary["projected_gain_pct"] = summary["predicted_change_pct"]
    summary["projected_gain"] = round(summary["last_known_price"] * summary["predicted_change_pct"] / 100, 2)
    save_projection_json(summary, ticker, output_dir)
    return summary


def run_from_intent():
    data = load_intent()
    intents = data.get("intent", [])
    if isinstance(intents, str): intents = [intents]
    if "projection" not in intents:
        print(f"Intent {intents} does not include 'projection' - skipping predictions.")
        return []
    timeframe, tickers = data.get("timeframe", {}), data.get("tickers", [])
    results = []
    for ticker in tickers:
        try: results.append(predict_stock(ticker, timeframe))
        except Exception as exc: print(f"[F3 tools/prediction] {ticker} failed: {exc}")
    return results


if __name__ == "__main__":
    print(json.dumps(run_from_intent(), indent=2))
