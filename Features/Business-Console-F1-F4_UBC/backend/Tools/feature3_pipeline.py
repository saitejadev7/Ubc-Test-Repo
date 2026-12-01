"""API-facing orchestration for the Feature 3 Tools.

The tools remain independently executable. This module composes them for the
Feature 3 API without using a shared intent.json as request state (which would
race when two users call the API at the same time).
"""
from __future__ import annotations
from datetime import datetime
from typing import Any

from Tools.feature3_text_to_ticker import resolve_tickers
from Tools.feature3_text_to_intent import extract_intent
from Tools.feature3_text_to_news import get_news, rate_news, resolve_news_lookback
from Tools.feature3_stock_prediction import predict_stock


def resolve_request(query: str, portfolio_symbols: list[str] | None = None) -> dict[str, Any]:
    """Resolve the user query into tool-owned tickers, intents and timeframe."""
    ticker_error = None
    try:
        tickers = resolve_tickers(query or "")
    except Exception as exc:
        ticker_error = str(exc)
        tickers = []
    intent_result = extract_intent(query or "", fallback=True)
    tickers = list(dict.fromkeys(str(t).strip().upper() for t in tickers if t))[:5]
    portfolio = list(dict.fromkeys(str(t).strip().upper() for t in (portfolio_symbols or []) if t))[:5]
    predictions = []
    if "projection" in intent_result.get("intent", []):
        timeframe = intent_result.get("timeframe") or {}
        years = _timeframe_years(timeframe)
        for ticker in tickers:
            predictions.append({"ticker": ticker, "predict": True, "years": years, "timeframe": timeframe})
    return {
        "tickers": tickers,
        "portfolio_tickers": portfolio,
        "all_tickers": list(dict.fromkeys(tickers + portfolio))[:10],
        "intent": intent_result.get("intent", ["unclear"]),
        "timeframe": intent_result.get("timeframe", {}),
        "intent_source": intent_result.get("source", "groq"),
        "ticker_error": ticker_error,
        "predictions": predictions,
    }


def _timeframe_years(timeframe: dict | None) -> float:
    timeframe = timeframe or {}
    if timeframe.get("relative") is True and isinstance(timeframe.get("value"), int):
        value, unit = timeframe["value"], timeframe.get("unit")
        factors = {"days": 1 / 365.25, "weeks": 7 / 365.25, "months": 1 / 12, "years": 1}
        return max(1 / 365.25, value * factors.get(unit, 1))
    # Preserve Feature 3's historical default of a 3-year forecast when the
    # user asks for a projection without giving a horizon.
    return 3.0


def fetch_news_context(tickers: list[str], query: str, timeframe: dict | None = None,
                       max_articles: int = 10) -> dict:
    """Fetch/rate news using the Tool implementation and return csv_analyzer's schema."""
    result = {"company": {}, "market": [], "meta": {"tickers_received": list(tickers), "status": "tools"}}
    start_date, end_date = resolve_news_lookback(timeframe)
    for ticker in tickers:
        try:
            articles = get_news(ticker, start_date, end_date)[:max_articles]
            rated = rate_news(articles, ticker, query, max_articles=max_articles)
            rated_articles = rated.get("articles", {})
            normalized = []
            for index, article in enumerate(articles):
                rating = rated_articles.get(str(index), {})
                summary = rating.get("summary") or article.get("summary", "")
                conclusion = rating.get("conclusion")
                score = rating.get("importance_score")
                if conclusion:
                    summary = f"{summary} Investor relevance: {conclusion}"
                if score is not None:
                    summary = f"{summary} (importance {score}/10)"
                normalized.append({
                    "headline": article.get("headline", ""),
                    "summary": summary,
                    "source": article.get("source", ""),
                    "datetime": article.get("datetime", 0),
                    "url": article.get("url", ""),
                })
            result["company"][ticker] = {"country": "Unknown", "articles": normalized}
        except Exception as exc:
            print(f"[F3 tools/news] {ticker} news failed: {exc}")
    result["meta"]["date_range"] = {"from": start_date.strftime("%Y-%m-%d"), "to": end_date.strftime("%Y-%m-%d")}
    return result


def run_forecast(ticker: str, timeframe: dict | None = None, years: float | None = None, amount: float = 1000.0) -> dict:
    """Run the tool forecast and adapt its result to Feature 3's legacy schema."""
    tf = dict(timeframe or {})
    usable_relative = (
        tf.get("relative") is True
        and isinstance(tf.get("value"), int)
        and tf.get("unit") in {"days", "weeks", "months", "years"}
    )
    usable_explicit = (
        tf.get("relative") is False
        and isinstance(tf.get("explicit_date"), str)
        and tf.get("explicit_date") not in ("unknown", "", "none", "None")
    )
    if not usable_relative and not usable_explicit:
        # Preserve old F3 behavior (3-year default), while the standalone tool
        # continues to use its own documented 3-month default.
        whole_years = max(1, int(round(years if years is not None else 3.0)))
        tf = {"relative": True, "value": whole_years, "unit": "years", "explicit_date": "unknown"}
    summary = predict_stock(ticker, tf)
    gain_pct = float(summary.get("predicted_change_pct") or 0.0)
    projected_gain = round(float(amount) * gain_pct / 100.0, 2)
    return {
        "symbol": ticker,
        "invested": float(amount),
        "units_bought": round(float(amount) / summary["last_known_price"], 4) if summary.get("last_known_price") else None,
        "current_price": summary.get("last_known_price"),
        "projected_price": summary.get("end_price_predicted"),
        "projected_years": summary.get("projected_years", years if years is not None else 3.0),
        "projected_value": round(float(amount) + projected_gain, 2),
        "projected_gain": projected_gain,
        "projected_gain_pct": gain_pct,
        "model": "prophet_tools",
        "tool_summary": summary,
    }
