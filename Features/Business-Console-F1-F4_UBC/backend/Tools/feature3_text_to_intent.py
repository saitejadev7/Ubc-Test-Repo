"""Intent and timeframe extraction tools for Feature 3.

Functions are import-safe and can be used directly by the API. The standalone
JSON workflow remains available via ``python feature3_text_to_intent.py``.
"""
from __future__ import annotations
import threading
import json
import os
import re
import calendar
from pathlib import Path
if __package__:
    from .feature3_llm import complete
else:  # Standalone script execution from backend/Tools.
    from feature3_llm import complete

TOOLS_DIR = Path(__file__).resolve().parent
INTENT_DIR = TOOLS_DIR / "Ticker_Storage + Lookup"
INTENT_FILENAME = "intent.json"
VALID_INTENTS = ["projection", "news", "unclear"]
VALID_UNITS = ["days", "weeks", "months", "years"]
UNKNOWN = "unknown"
EMPTY_TIMEFRAME = {"relative": UNKNOWN, "value": UNKNOWN, "unit": UNKNOWN, "explicit_date": UNKNOWN}
DEFAULT_INTENT_STRUCTURE = {"query": None, "tickers": [], "intent": UNKNOWN, "timeframe": dict(EMPTY_TIMEFRAME)}


def ask_llm(prompt: str, temperature: float = 0, timeout: int = 25) -> str:
    return complete(prompt, temperature=temperature, max_completion_tokens=300, timeout=timeout)


def classify_intent(query: str) -> list[str]:
    prompt = f'''You classify requests for an investment assistant. Labels:
- projection: asks for a future stock-price/performance forecast
- news: asks for recent company news, updates, or what has been happening
- unclear: only if neither applies
A query can have both projection and news. Return exactly: INTENT: <comma-separated labels>
Examples: "latest news on Meta" => INTENT: news; "Tesla in 6 months" => INTENT: projection;
"news and a projection for Nvidia" => INTENT: news, projection; "Tell me about Cisco" => INTENT: unclear.
USER QUERY: {query}'''
    raw = ask_llm(prompt)
    match = re.search(r"INTENT:\s*(.+)", raw, re.IGNORECASE)
    if not match:
        return ["unclear"]
    found = []
    for token in re.findall(r"[a-zA-Z]+", match.group(1).lower()):
        if token in VALID_INTENTS and token not in found:
            found.append(token)
    if len(found) > 1 and "unclear" in found:
        found.remove("unclear")
    return found or ["unclear"]


def extract_timeframe(query: str) -> dict:
    prompt = f'''Extract a projection timeframe from the user query. Output exactly four lines:
RELATIVE: true or false
VALUE: whole number or none
UNIT: days, weeks, months, years, or none
EXPLICIT_DATE: YYYY-MM-DD or none
For relative timeframes, date must be none. For explicit dates, value/unit must be none.
If none was specified, relative=false and all other fields=none. Do not guess.
Examples: "in 6 months" => true / 6 / months / none; "by December 2027" => false / none / none / 2027-12-31.
USER QUERY: {query}'''
    raw = ask_llm(prompt)
    relative_match = re.search(r"RELATIVE:\s*(true|false)", raw, re.I)
    value_match = re.search(r"VALUE:\s*(\d+)", raw, re.I)
    unit_match = re.search(r"UNIT:\s*(days|weeks|months|years)", raw, re.I)
    date_match = re.search(r"EXPLICIT_DATE:\s*(\d{4}-\d{2}-\d{2})", raw, re.I)
    return {
        "relative": relative_match.group(1).lower() == "true" if relative_match else UNKNOWN,
        "value": int(value_match.group(1)) if value_match else UNKNOWN,
        "unit": unit_match.group(1).lower() if unit_match else UNKNOWN,
        "explicit_date": date_match.group(1) if date_match else UNKNOWN,
    }


def _heuristic_intent(query: str) -> list[str]:
    q = (query or "").lower()
    intents = []
    if re.search(r"\b(forecast|predict|projection|projected|future|in\s+\d+\s+(day|week|month|year)|next\s+(day|week|month|year)|by\s+(20\d{2}|jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec))", q):
        intents.append("projection")
    if re.search(r"\b(news|latest|recent|recently|updates?|happening|developments?|announcements?)\b", q):
        intents.append("news")
    return intents or ["unclear"]


def _heuristic_timeframe(query: str) -> dict:
    q = (query or "").lower()
    match = re.search(r"\b(?:in|next|over the next)\s+(\d+)\s+(days?|weeks?|months?|years?)\b", q)
    if match:
        unit = match.group(2).rstrip("s") + ("s" if int(match.group(1)) != 1 else "")
        return {"relative": True, "value": int(match.group(1)), "unit": unit, "explicit_date": UNKNOWN}
    if re.search(r"\bnext\s+year\b", q):
        return {"relative": True, "value": 1, "unit": "years", "explicit_date": UNKNOWN}
    explicit = re.search(r"\bby\s+(20\d{2})-(\d{2})-(\d{2})\b", q)
    if explicit:
        date = f"{explicit.group(1)}-{explicit.group(2)}-{explicit.group(3)}"
        return {"relative": False, "value": UNKNOWN, "unit": UNKNOWN, "explicit_date": date}
    month_names = {name.lower(): index for index, name in enumerate(calendar.month_name) if name}
    month_names.update({name.lower(): index for index, name in enumerate(calendar.month_abbr) if name})
    explicit = re.search(r"\bby\s+(january|february|march|april|may|june|july|august|september|october|november|december|jan|feb|mar|apr|jun|jul|aug|sep|sept|oct|nov|dec)\s+(20\d{2})\b", q)
    if explicit:
        month = month_names[explicit.group(1)]
        year = int(explicit.group(2))
        last_day = calendar.monthrange(year, month)[1]
        return {"relative": False, "value": UNKNOWN, "unit": UNKNOWN,
                "explicit_date": f"{year:04d}-{month:02d}-{last_day:02d}"}
    explicit = re.search(r"\bby\s+(20\d{2})\b", q)
    if explicit:
        year = int(explicit.group(1))
        return {"relative": False, "value": UNKNOWN, "unit": UNKNOWN, "explicit_date": f"{year:04d}-12-31"}
    return dict(EMPTY_TIMEFRAME)


def extract_intent(query: str, fallback: bool = True) -> dict:
    """Return intent + timeframe; use deterministic fallback if Groq is unavailable."""
    if not query or not query.strip():
        return {"intent": ["unclear"], "timeframe": dict(EMPTY_TIMEFRAME), "source": "empty_query"}
    try:
        intents = classify_intent(query)
        timeframe = extract_timeframe(query) if "projection" in intents else dict(EMPTY_TIMEFRAME)
        return {"intent": intents, "timeframe": timeframe, "source": "groq"}
    except Exception as exc:
        if not fallback:
            raise
        print(f"[F3 tools/intent] Groq unavailable; using heuristic fallback: {exc}")
        intents = _heuristic_intent(query)
        timeframe = _heuristic_timeframe(query) if "projection" in intents else dict(EMPTY_TIMEFRAME)
        return {"intent": intents, "timeframe": timeframe, "source": "fallback"}


def load_intent_file(intent_dir: str | Path = INTENT_DIR, filename: str = INTENT_FILENAME) -> dict:
    path = Path(intent_dir) / filename
    if not path.exists():
        return {**DEFAULT_INTENT_STRUCTURE, "timeframe": dict(EMPTY_TIMEFRAME)}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else {**DEFAULT_INTENT_STRUCTURE}
    except (OSError, json.JSONDecodeError):
        return {**DEFAULT_INTENT_STRUCTURE, "timeframe": dict(EMPTY_TIMEFRAME)}


def save_intent_file(intent_data: dict, intent_dir: str | Path = INTENT_DIR, filename: str = INTENT_FILENAME) -> str:
    path = Path(intent_dir) / filename
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + f".{threading.get_ident()}.tmp")
    tmp.write_text(json.dumps(intent_data, indent=4, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)
    return str(path)


def update_intent_with_classification(intent_data: dict, result: dict, intent_dir: str | Path = INTENT_DIR) -> str:
    intent_data["intent"] = result["intent"]
    intent_data["timeframe"] = result["timeframe"]
    return save_intent_file(intent_data, intent_dir=intent_dir)


if __name__ == "__main__":
    data = load_intent_file()
    query = data.get("query") or "Between Cisco and Chevron, what's been happening recently?"
    data["query"] = query
    result = extract_intent(query)
    update_intent_with_classification(data, result)
    print(json.dumps(data, indent=2))
