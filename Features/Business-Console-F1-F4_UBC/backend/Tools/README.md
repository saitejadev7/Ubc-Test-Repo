# Feature 3 Investment Intelligence Tools

These scripts are reusable modules and can still be run independently. The API-facing integration is in `feature3_pipeline.py` and `Feature3 - Investement Intelligence/F3Insights.py`.

## Active API flow

`main.py` → `/pf/portfolio-analysis` → `F3Insights.run_analysis()` → `Tools/feature3_pipeline.py`

The Tools are the primary implementation for:
- ticker resolution (`feature3_text_to_ticker.py`)
- intent and timeframe extraction (`feature3_text_to_intent.py`)
- Finnhub news retrieval and article ratings (`feature3_text_to_news.py`)
- Prophet forecasting (`feature3_stock_prediction.py`)

The existing Feature 3 modules remain in place for portfolio context, historical analysis, geographic exposure, domestic recommendations, final Groq response formatting, memory, and as fallbacks if a tool/provider is unavailable. This is intentional to preserve the current API and response behavior during migration.

## Configuration

Set `GROQ_API_KEY` for Feature 3 AI tools and `FINNHUB_API_KEY` for news retrieval. Ticker resolution, intent/timeframe extraction, article ratings, and the final Ask Elly response use Groq's `openai/gpt-oss-120b` model by default. Override it with `F3_GROQ_MODEL` if needed. If the Groq key or service is unavailable, ticker, intent, and news tools use their existing safe fallbacks where possible.

## Standalone use

Run from the backend root, for example:

```powershell
python Tools/feature3_text_to_ticker.py
python Tools/feature3_text_to_intent.py
python Tools/feature3_text_to_news.py
python Tools/feature3_stock_prediction.py
```

The standalone scripts use `Tools/Ticker_Storage + Lookup/intent.json`. The API integration does not use that shared file as per-request state, avoiding cross-request races.

## Migration safety

- No API routes or request/response contracts are changed.
- Tool scripts do not execute network workflows merely because they are imported.
- Tool output paths are anchored to this folder rather than the current working directory.
- If tool-based news returns no usable articles, the old `csv_analyzer` news path remains available.
- If tool forecasting fails for a ticker, the old Prophet helper is attempted.
