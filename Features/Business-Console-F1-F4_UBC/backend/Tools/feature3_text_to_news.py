"""Financial-news retrieval and article-rating tools for Feature 3.

Safe to import: no network calls are performed until a function is invoked.
The existing standalone workflow remains available under ``__main__``.
"""
from __future__ import annotations
import threading
import json
import os
import re
from datetime import datetime, timedelta
from pathlib import Path
from dateutil.relativedelta import relativedelta
import requests
if __package__:
    from .feature3_llm import complete
else:  # Standalone script execution from backend/Tools.
    from feature3_llm import complete

TOOLS_DIR = Path(__file__).resolve().parent
INTENT_DIR = TOOLS_DIR / "Ticker_Storage + Lookup"
INTENT_FILENAME = "intent.json"
NEWS_OUTPUT_DIR = INTENT_DIR / "News"
FINNHUB_API_KEY = os.environ.get("FINNHUB_API_KEY", "")
VALID_UNITS = ["days", "weeks", "months", "years"]
DEFAULT_LOOKBACK_MONTHS = 3


def load_intent(intent_dir: str | Path = INTENT_DIR, filename: str = INTENT_FILENAME) -> dict:
    path = Path(intent_dir) / filename
    if not path.exists():
        raise FileNotFoundError(f"Could not find '{path}'. Run the intent extraction step first.")
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def resolve_news_lookback(timeframe: dict | None, default_months: int = DEFAULT_LOOKBACK_MONTHS):
    end_date = datetime.now()
    timeframe = timeframe or {}
    relative, value, unit = timeframe.get("relative"), timeframe.get("value"), timeframe.get("unit")
    usable = relative is True and isinstance(value, int) and unit in VALID_UNITS
    if usable:
        if unit == "days": start_date = end_date - timedelta(days=value)
        elif unit == "weeks": start_date = end_date - timedelta(weeks=value)
        elif unit == "months": start_date = end_date - relativedelta(months=value)
        else: start_date = end_date - relativedelta(years=value)
    else:
        start_date = end_date - relativedelta(months=default_months)
    return start_date, end_date


def get_news(ticker: str, start_date: datetime, end_date: datetime, timeout: int = 20) -> list[dict]:
    if not FINNHUB_API_KEY:
        raise RuntimeError("FINNHUB_API_KEY is not configured")
    response = requests.get("https://finnhub.io/api/v1/company-news", params={
        "symbol": ticker, "from": start_date.strftime("%Y-%m-%d"),
        "to": end_date.strftime("%Y-%m-%d"), "token": FINNHUB_API_KEY,
    }, timeout=timeout)
    response.raise_for_status()
    news = response.json()
    if not isinstance(news, list):
        return []
    return [{"headline": a.get("headline", ""), "summary": a.get("summary", ""),
             "source": a.get("source", ""), "datetime": a.get("datetime", 0), "url": a.get("url", "")}
            for a in news if isinstance(a, dict)]


def _fallback_rating(article: dict) -> dict:
    summary = (article.get("summary") or article.get("headline") or "No article summary available.").strip()
    return {"summary": summary, "conclusion": "Automated relevance rating was unavailable; review the source article.",
            "importance_score": None}


def rate_news(news: list[dict], ticker: str, query: str, output_dir: str | Path = NEWS_OUTPUT_DIR,
              max_articles: int = 10, timeout: int = 25) -> dict:
    """Rate articles individually. If Groq is down, preserve source summaries."""
    results: dict[str, dict] = {}
    for index, article in enumerate((news or [])[:max_articles]):
        prompt = f'''You are evaluating ONE financial news article for {ticker}.
Return exactly:
SUMMARY: a brief factual summary
CONCLUSION: investor relevance in one or two sentences
IMPORTANCE SCORE: X/10
Score must be a whole number from 1 to 10. Do not invent facts.
USER QUERY: {query}
HEADLINE: {article.get('headline', '')}
SUMMARY: {article.get('summary', '')}
SOURCE: {article.get('source', '')}'''
        try:
            raw = complete(
                prompt,
                system="Summarize financial news accurately. Do not add facts absent from the article.",
                temperature=0,
                max_completion_tokens=300,
                timeout=timeout,
            )
            sm = re.search(r"SUMMARY:\s*(.*?)(?=\n\s*CONCLUSION:|\Z)", raw, re.I | re.S)
            cm = re.search(r"CONCLUSION:\s*(.*?)(?=\n\s*IMPORTANCE SCORE:|\Z)", raw, re.I | re.S)
            score = re.search(r"IMPORTANCE SCORE:\s*(\d+)\s*/\s*10", raw, re.I)
            if sm and cm:
                score_value = int(score.group(1)) if score else None
                if score_value is not None and not 1 <= score_value <= 10:
                    score_value = None
                results[str(index)] = {"summary": sm.group(1).strip(), "conclusion": cm.group(1).strip(),
                                       "importance_score": score_value}
            else:
                results[str(index)] = _fallback_rating(article)
        except Exception as exc:
            print(f"[F3 tools/news] Article rating unavailable for {ticker} #{index}: {exc}")
            results[str(index)] = _fallback_rating(article)

    output_data = {"ticker": ticker, "query": query, "articles": results}
    out_dir = Path(output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    out_path = out_dir / f"{ticker}_news_analysis.json"
    tmp = out_path.with_suffix(out_path.suffix + f".{threading.get_ident()}.tmp")
    tmp.write_text(json.dumps(output_data, indent=2, ensure_ascii=False), encoding="utf-8")
    tmp.replace(out_path)
    return output_data


def fetch_and_rate_news(ticker: str, query: str, timeframe: dict | None = None,
                        max_articles: int = 10) -> dict:
    start_date, end_date = resolve_news_lookback(timeframe)
    articles = get_news(ticker, start_date, end_date)
    return rate_news(articles[:max_articles], ticker, query, max_articles=max_articles)


def main():
    data = load_intent()
    query = data.get("query") or ""
    intents = data.get("intent", [])
    if isinstance(intents, str): intents = [intents]
    if "news" not in intents:
        print(f"Intent {intents} does not include 'news' - skipping news retrieval.")
        return
    tickers = data.get("tickers", [])
    if not tickers:
        print("No tickers found in intent.json - nothing to fetch news for.")
        return
    timeframe = data.get("timeframe", {})
    for ticker in tickers:
        try:
            print(json.dumps(fetch_and_rate_news(ticker, query, timeframe), indent=2))
        except Exception as exc:
            print(f"[F3 tools/news] Failed for {ticker}: {exc}")


if __name__ == "__main__":
    main()
