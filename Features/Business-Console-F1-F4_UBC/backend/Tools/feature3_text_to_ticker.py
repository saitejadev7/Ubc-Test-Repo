"""Ticker extraction tools for Feature 3 Investment Intelligence.

This module is safe to import from the API. Its standalone demo only runs when
executed directly. Company data and intent files are resolved relative to this
file, not the process working directory.
"""
from __future__ import annotations
import threading

import json
import re
from pathlib import Path
from typing import Any

from rapidfuzz import process, fuzz
if __package__:
    from .feature3_llm import complete
else:  # Standalone script execution from backend/Tools.
    from feature3_llm import complete

TOOLS_DIR = Path(__file__).resolve().parent
INTENT_DIR = TOOLS_DIR / "Ticker_Storage + Lookup"
INTENT_FILENAME = "intent.json"
COMPANIES_FILE = INTENT_DIR / "companies.json"
MAX_TICKERS = 5

DEFAULT_INTENT_STRUCTURE = {
    "query": None,
    "tickers": [],
    "intent": ["unclear"],
    "timeframe": {"relative": "unknown", "value": "unknown", "unit": "unknown", "explicit_date": "unknown"},
}


def load_companies(companies_file: str | Path = COMPANIES_FILE) -> list[dict[str, Any]]:
    path = Path(companies_file)
    with path.open("r", encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, list):
        raise ValueError(f"Expected a list of companies in {path}")
    return [x for x in data if isinstance(x, dict) and x.get("name") and x.get("ticker")]


def find_candidates(query: str, company_threshold: int = 65, ticker_threshold: int = 80,
                    companies: list[dict[str, Any]] | None = None) -> list[dict[str, Any]]:
    """Return fuzzy company/ticker candidates for the LLM to disambiguate."""
    if not query or not query.strip():
        return []
    companies = companies if companies is not None else load_companies()
    company_names = [str(c["name"]).lower() for c in companies]
    ticker_names = [str(c["ticker"]).lower() for c in companies]
    words = re.findall(r"[a-z0-9]+", query.lower())
    candidates = list(words)
    candidates.extend(words[i] + " " + words[i + 1] for i in range(len(words) - 1))
    candidates.extend(" ".join(words[i:i + 3]) for i in range(len(words) - 2))
    matches: list[dict[str, Any]] = []
    for candidate in candidates:
        name_result = process.extractOne(candidate, company_names, scorer=fuzz.ratio)
        if name_result:
            _, score, index = name_result
            if score >= company_threshold:
                matches.append({"query_term": candidate, "company": companies[index]["name"],
                                "ticker": str(companies[index]["ticker"]).upper(),
                                "score": round(float(score), 1), "match_type": "company"})
        if " " not in candidate and len(candidate) >= 2:
            ticker_result = process.extractOne(candidate, ticker_names, scorer=fuzz.ratio)
            if ticker_result:
                _, score, index = ticker_result
                if score >= ticker_threshold:
                    matches.append({"query_term": candidate, "company": companies[index]["name"],
                                    "ticker": str(companies[index]["ticker"]).upper(),
                                    "score": round(float(score), 1), "match_type": "ticker"})
    unique: dict[str, dict[str, Any]] = {}
    for match in matches:
        ticker = match["ticker"]
        if ticker not in unique or match["score"] > unique[ticker]["score"]:
            unique[ticker] = match
    return list(unique.values())


def ask_llm(query: str, matches: list[dict[str, Any]], timeout: int = 25) -> str:
    candidate_text = "\n".join(
        f"- {m['company']} ({m['ticker']}) [matched '{m['query_term']}', score: {m['score']}]"
        for m in matches
    ) or "(no candidates)"
    prompt = f'''You identify only companies or stocks the user actually refers to.
USER QUERY: {query}
POSSIBLE MATCHES:\n{candidate_text}
Ignore ordinary-word fuzzy matches. A misspelling can refer to a company. Return ONLY JSON
with one key "tickers" containing at most {MAX_TICKERS} valid tickers. If none, return {{"tickers": []}}.'''
    return complete(
        prompt,
        system="Identify only explicitly referenced public companies or stock tickers. Return valid JSON.",
        temperature=0,
        max_completion_tokens=300,
        timeout=timeout,
        json_mode=True,
    )


def _strict_fallback_tickers(query: str, companies: list[dict[str, Any]]) -> list[str]:
    """Conservative fallback used when Groq is unavailable; avoids fuzzy guesses."""
    q = query.lower()
    found: list[str] = []
    # Match full company names first (longest names first).
    for company in sorted(companies, key=lambda x: len(str(x["name"])), reverse=True):
        name = str(company["name"]).strip()
        ticker = str(company["ticker"]).strip().upper()
        if name and re.search(r"(?<!\w)" + re.escape(name.lower()) + r"(?!\w)", q):
            if ticker not in found:
                found.append(ticker)

    # Conservative company-name aliases: allow a query like "Cisco" to match
    # "CISCO SYSTEMS INC" when Groq is unavailable. Only use distinctive
    # first-name tokens, not common words that could create many false matches.
    first_token_counts: dict[str, int] = {}
    for company in companies:
        name_tokens = re.findall(r"[a-z0-9]+", str(company.get("name", "")).lower())
        if name_tokens:
            first_token_counts[name_tokens[0]] = first_token_counts.get(name_tokens[0], 0) + 1
    query_tokens = set(re.findall(r"[a-z0-9]+", q))
    generic = {
        "the", "new", "american", "national", "global", "first", "united", "international",
        "general", "western", "central", "china", "bank", "group", "news", "what", "latest",
        "recent", "between", "and", "about", "stock", "stocks", "share", "shares", "company",
        "investment", "investments", "performance", "forecast", "predict", "prediction", "projection",
        "price", "market", "tell", "regarding", "any", "their", "its", "could", "please", "give",
        "information", "recently", "happening", "doing", "how", "are", "is", "with", "from", "for",
        "you", "me", "this", "that", "has", "have", "been", "what", "can", "about", "latest",
    }
    for company in companies:
        name_tokens = re.findall(r"[a-z0-9]+", str(company.get("name", "")).lower())
        if not name_tokens:
            continue
        alias = name_tokens[0]
        ticker = str(company.get("ticker", "")).strip().upper()
        if alias in query_tokens and len(alias) >= 3 and alias not in generic and first_token_counts.get(alias, 0) == 1:
            if ticker and ticker not in found:
                found.append(ticker)

    # Explicit ticker tokens only. Avoid accepting common 1-letter tokens.
    ticker_map = {str(c["ticker"]).upper() for c in companies}
    tokens = re.findall(r"(?<![A-Za-z0-9])\$?[A-Za-z][A-Za-z0-9.-]{1,9}(?![A-Za-z0-9])", query)
    for raw_token in tokens:
        # In fallback mode, only trust explicitly upper-case ticker notation
        # (e.g. AAPL or $TSLA); ordinary words such as "on" must not become tickers.
        if raw_token.startswith("$") or raw_token.isupper():
            token = raw_token.lstrip("$").upper()
            if token in ticker_map and token not in found:
                found.append(token)
    return found[:MAX_TICKERS]


def resolve_tickers(query: str, max_tickers: int = MAX_TICKERS) -> list[str]:
    """Resolve user-mentioned tickers using GPT-OSS with a conservative fallback.

    If Groq is unavailable, use conservative exact company/ticker matching rather
    than sending guessed fuzzy matches into market-data providers.
    """
    companies = load_companies()
    if not query or not query.strip():
        return []
    matches = find_candidates(query, companies=companies)
    try:
        raw = ask_llm(query, matches)
        parsed = json.loads(raw)
        raw_tickers = parsed.get("tickers", []) if isinstance(parsed, dict) else []
        valid = {str(c["ticker"]).upper() for c in companies}
        resolved = []
        for item in raw_tickers if isinstance(raw_tickers, list) else []:
            ticker = str(item).strip().upper()
            if ticker in valid and ticker not in resolved:
                resolved.append(ticker)
        if resolved:
            return resolved[:max_tickers]
        # An explicit empty result from the LLM is authoritative.
        return []
    except Exception as exc:
        print(f"[F3 tools/ticker] LLM resolution unavailable; using exact-match fallback: {exc}")
        return _strict_fallback_tickers(query, companies)[:max_tickers]


def load_intent_file(intent_dir: str | Path = INTENT_DIR, filename: str = INTENT_FILENAME) -> dict:
    path = Path(intent_dir) / filename
    if not path.exists():
        return {**DEFAULT_INTENT_STRUCTURE, "timeframe": dict(DEFAULT_INTENT_STRUCTURE["timeframe"])}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else {**DEFAULT_INTENT_STRUCTURE}
    except (json.JSONDecodeError, OSError):
        return {**DEFAULT_INTENT_STRUCTURE, "timeframe": dict(DEFAULT_INTENT_STRUCTURE["timeframe"])}


def save_intent_file(intent_data: dict, intent_dir: str | Path = INTENT_DIR,
                     filename: str = INTENT_FILENAME) -> str:
    path = Path(intent_dir) / filename
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(path.suffix + f".{threading.get_ident()}.tmp")
    tmp.write_text(json.dumps(intent_data, indent=4, ensure_ascii=False), encoding="utf-8")
    tmp.replace(path)
    return str(path)


def update_intent_with_tickers(query: str, tickers: list[str], intent_dir: str | Path = INTENT_DIR) -> str:
    data = load_intent_file(intent_dir=intent_dir)
    data["query"] = query
    data["tickers"] = tickers[:MAX_TICKERS]
    return save_intent_file(data, intent_dir=intent_dir)


if __name__ == "__main__":
    demo_query = "Between Cisco and Chevron, I'd like to see what's been happening recently with both of them."
    matches = find_candidates(demo_query)
    print(json.dumps(matches, indent=2))
    tickers = resolve_tickers(demo_query)
    print("Resolved tickers:", tickers)
    print("Saved intent:", update_intent_with_tickers(demo_query, tickers))
