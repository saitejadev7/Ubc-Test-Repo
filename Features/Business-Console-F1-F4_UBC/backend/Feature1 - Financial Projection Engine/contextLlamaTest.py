# Local Feature 1 forecasting utilities



from forecast import (



    load_prophet_historical,



    run_prophet_forecast,



    run_slider_forecast,



)











import os



import json



import re



from pathlib import Path



from typing import Optional







import requests



from groq import Groq



from fastapi import FastAPI, HTTPException



from pydantic import BaseModel, Field







try:



    from dotenv import load_dotenv







    load_dotenv(



        Path(__file__).resolve().parent.parent / ".env"



    )



except ImportError:



    pass











# ============================================================



# PATHS



# ============================================================







BASE_DIR = Path(__file__).resolve().parent.parent







MEMORY_DIR = BASE_DIR / "Llm Memory"











# ============================================================



# MEMORY IMPORTS



# ============================================================







import sys







if str(MEMORY_DIR) not in sys.path:



    sys.path.insert(0, str(MEMORY_DIR))











from memory_store import (



    store_qa,



    get_relevant_summaries_for_cluster,



    get_shared_collection,



    load_session_summaries,



    get_active_short_term_buffer,



    find_best_cluster,



)











# ============================================================



# CONFIGURATION (PROBLEM 6)



# ============================================================







FORECAST_API_URL = (



    "http&#x73;*\\:*//electrawireless-business-console.onrender.com"



    "/prophet-forecast"



)







MEMORY_SIMILARITY_THRESHOLD = 0.65







LLM_MODEL = "openai/gpt-oss-120b"







FORECAST_TIMEOUT = 30











# ============================================================



# FASTAPI



# ============================================================







app = FastAPI(



    title="Financial Analysis API",



    version="1.0.0",



)











# ============================================================



# REQUEST MODELS



# ============================================================







class DashboardParams(BaseModel):



    starting_mrr: float = Field(default=18000, ge=0)



    growth_rate: float = Field(default=8.0)



    churn_rate: float = Field(default=3.0)



    cogs_percent: float = Field(default=22.0, ge=0)



    marketing_spend: float = Field(default=4000.0, ge=0)



    payroll: float = Field(default=35000.0, ge=0)



    months: int = Field(default=12, ge=1, le=60)











class QuestionRequest(BaseModel):           #(PROBLEM 3)



    question: str = Field(min_length=1)



    conversation_id: Optional[str] = None



    dashboard: Optional[DashboardParams] = None











# ============================================================



# LLM CLIENT



# ============================================================







def get_llm_client() -> Groq:



    """



    Create the Groq client.



    """







    api_key = os.getenv("GROQ_API_KEY")







    if not api_key:



        raise RuntimeError(



            "GROQ_API_KEY is not configured."



        )







    return Groq(api_key=api_key)











# ============================================================



# FORECASTING)(PROBLEM 4)



# ============================================================







def get_forecast_context(



    params: DashboardParams,



):



    """



    Build historical and forecast context using the local



    Feature 1 forecasting pipeline.



    """







    try:



        historical = load_prophet_historical()







        prophet_forecast = run_prophet_forecast(



            params.months



        )







        slider_forecast = run_slider_forecast(



            starting_mrr=params.starting_mrr,



            growth_rate=params.growth_rate,



            churn_rate=params.churn_rate,



            cogs_percent=params.cogs_percent,



            marketing_spend=params.marketing_spend,



            payroll=params.payroll,



            months=params.months,



        )







    except Exception as exc:



        raise RuntimeError(



            f"Local forecast generation failed: {exc}"



        ) from exc







    return {



        "historical": historical,



        "prophet_forecast": prophet_forecast,



        "slider_forecast": slider_forecast,



    }











# ============================================================



# MEMORY RETRIEVAL



# ============================================================







def get_f1_memory_context(



    conversation_id: str,



    query: str,



    threshold: float = MEMORY_SIMILARITY_THRESHOLD,



) -> str:



    """



    Retrieve relevant memory for Feature 1.







    Memory consists of:







    1. Running conversation summary



    2. Recent verbatim conversation turns



    3. Relevant long-term memories



    """







    shared_memory = get_shared_collection()







    memory_blocks = []







    # --------------------------------------------------------



    # 1. Running conversation summary



    # --------------------------------------------------------







    try:



        session_state = load_session_summaries()







        running_summary = (



            session_state



            .get("summaries", {})



            .get(conversation_id, "")



        )







        if running_summary:



            memory_blocks.append(



                "Running summary of current conversation:\n"



                + running_summary



            )







    except Exception as exc:



        print(



            f"[Memory] Running summary failed: {exc}"



        )







    # --------------------------------------------------------



    # 2. Recent conversation turns



    # --------------------------------------------------------







    try:



        active_buffer = get_active_short_term_buffer(



            conversation_id,



            collection=shared_memory,



        )







        if active_buffer:







            recent_turns = [



                item[1]



                for item in active_buffer



                if len(item) > 1



            ]







            if recent_turns:



                memory_blocks.append(



                    "Recent conversation turns:\n"



                    + "\n\n".join(recent_turns)



                )







    except Exception as exc:



        print(



            f"[Memory] Short-term memory failed: {exc}"



        )







    # --------------------------------------------------------



    # 3. Long-term semantic memory



    # --------------------------------------------------------







    try:







        cluster_id, similarity = find_best_cluster(



            query



        )







        if (



            cluster_id



            and similarity >= threshold



        ):







            print(



                f"[Memory] Using cluster "



                f"{cluster_id} "



                f"(similarity={similarity:.4f})"



            )







            summaries = (



                get_relevant_summaries_for_cluster(



                    cluster_id,



                    collection=shared_memory,



                )



            )







            if summaries:



                memory_blocks.append(



                    "Relevant long-term memories:\n"



                    + "\n\n".join(summaries)



                )







        else:







            print(



                f"[Memory] No relevant long-term "



                f"memory found. "



                f"Similarity={similarity:.4f}"



            )







    except Exception as exc:



        print(



            f"[Memory] Long-term retrieval failed: {exc}"



        )







    return "\n\n".join(memory_blocks).strip()











# ============================================================



# PROMPT BUILDING (Dont need LLM here)



# ============================================================







def build_analysis_prompt(



    user_question: str,



    forecast_context: dict,



    current_params: DashboardParams,



    memory_context: str = "",



    market_context: Optional[dict] = None,



) -> str:



    """



    Build the prompt sent to the LLM.







    IMPORTANT:



    This function does NOT call the LLM.



    """







    prompt_sections = []



    # Keep the prompt comfortably below Groq's token-per-minute limit.

    # Forecast and memory data can be large, so only the most relevant

    # portion is included in the LLM prompt.

    def _compact_forecast(value, max_items=12, max_chars=5000):

        if isinstance(value, list):

            items = value[-max_items:] if len(value) > max_items else value

            compact = json.dumps(items, separators=(",", ":"), default=str)

        elif isinstance(value, dict):

            compact = json.dumps(value, separators=(",", ":"), default=str)

        else:

            compact = str(value)

        return compact[:max_chars]



    def _compact_memory(value, max_chars=2500):

        if not value:

            return ""

        return str(value)[-max_chars:]







    # --------------------------------------------------------



    # SYSTEM ROLE



    # --------------------------------------------------------







    prompt_sections.append(



        """



You are a financial analysis assistant.







Your job is to analyze financial what-if scenarios



using only the information supplied to you.







Do not invent financial data.







Clearly distinguish:



*\-* supplied data



*\-* calculated values



*\-* assumptions



*\-* potential risks



"""



    )







    # --------------------------------------------------------



    # DASHBOARD VALUES



    # --------------------------------------------------------







    dashboard_section = f"""



CURRENT DASHBOARD VALUES







Starting MRR:



${current_params.starting_mrr:,.2f}







Monthly Growth Rate:



{current_params.growth_rate}%







Monthly Churn Rate:



{current_params.churn_rate}%







COGS:



{current_params.cogs_percent}%







Monthly Marketing Spend:



${current_params.marketing_spend:,.2f}







Monthly Payroll:



${current_params.payroll:,.2f}







Forecast Horizon:



{current_params.months} months



"""







    prompt_sections.append(dashboard_section)







    # --------------------------------------------------------



    # FORECAST DATA



    # --------------------------------------------------------







    forecast_section = f"""



FORECAST DATA







Historical Data:



{_compact_forecast(forecast_context.get("historical", []), max_items=12, max_chars=3500)}







Prophet Forecast:



{_compact_forecast(forecast_context.get("prophet_forecast", []), max_items=12, max_chars=3500)}







Slider Forecast:



{_compact_forecast(forecast_context.get("slider_forecast", []), max_items=12, max_chars=5000)}



"""







    prompt_sections.append(forecast_section)







    # --------------------------------------------------------



    # MEMORY



    # --------------------------------------------------------







    if memory_context:







        prompt_sections.append(



            f"""



RELEVANT CONVERSATION MEMORY







{_compact_memory(memory_context)}



"""



        )







    # --------------------------------------------------------



    # MARKET DATA



    # --------------------------------------------------------







    if market_context:







        prompt_sections.append(



            build_market_context(



                market_context



            )



        )







    # --------------------------------------------------------



    # USER QUESTION



    # --------------------------------------------------------







    prompt_sections.append(



        f"""



USER QUESTION







{user_question}



"""



    )







    # --------------------------------------------------------



    # OUTPUT FORMAT



    # --------------------------------------------------------







    prompt_sections.append(



        """



OUTPUT FORMAT







*\\=*== Analysis (Short Summary) ===



2–3 concise sentences.







*\\=*== Analysis (Detailed) ===



Explain the financial impact and cause-and-effect



relationships.







*\\=*== Suggestions ===







Positives:



*\-* Potential benefit



*\-* Potential benefit







Negatives:



*\-* Potential risk



*\-* Potential risk







Next Steps:



1*\.* Highest priority action



2*\.* Second priority action



3*\.* Third priority action







Rules:







1*\.* Use the current dashboard values as the baseline.



2*\.* Relative changes should be calculated relative



   to the supplied dashboard value.



3*\.* Do not invent missing financial data.



4*\.* Use simple language.



5*\.* Do not ask the user for clarification.



6*\.* Clearly identify which company a news headline



   refers to.



7*\.* Stop after the Next Steps section.



"""



    )







    prompt = "\n\n".join(prompt_sections)

    print(f"[Feature 1] Prompt size: {len(prompt):,} characters")

    return prompt











# ============================================================



# MARKET CONTEXT



# ============================================================







def build_market_context(



    market_context: dict,



) -> str:



    """



    Convert market data into prompt-readable text.



    """







    lines = [



        "LIVE MARKET DATA",



        "",



    ]







    ticker_data = (



        market_context.get("ticker_data") or {}



    )







    for symbol, data in ticker_data.items():







        lines.append(f"{symbol}:")







        if data.get("current_price") is not None:



            lines.append(



                f"Current price: "



                f"${data['current_price']}"



            )







        if data.get("one_year_cagr") is not None:



            lines.append(



                f"1-year CAGR: "



                f"{data['one_year_cagr']}%"



            )







        if data.get("volatility_pct") is not None:



            lines.append(



                f"Annualised volatility: "



                f"{data['volatility_pct']}%"



            )







        if data.get("pe_ratio") is not None:



            lines.append(



                f"P/E ratio: "



                f"{data['pe_ratio']}"



            )







        if data.get("sector"):



            lines.append(



                f"Sector: {data['sector']}"



            )







        if (



            data.get("fifty_two_week_high")



            and data.get("fifty_two_week_low")



        ):



            lines.append(



                "52-week range: "



                f"${data['fifty_two_week_low']} – "



                f"${data['fifty_two_week_high']}"



            )







    # --------------------------------------------------------



    # Hypothetical projection



    # --------------------------------------------------------







    projection = market_context.get(



        "hypothetical_projection"



    )







    if projection:







        lines.extend(



            [



                "",



                "HYPOTHETICAL PROJECTION",



                (



                    f"Investment: "



                    f"${projection['invested']:,.2f}"



                ),



                (



                    f"Units: "



                    f"{projection['units_bought']}"



                ),



                (



                    f"Projected value: "



                    f"${projection['projected_value']:,.2f}"



                ),



                (



                    f"Projected gain: "



                    f"${projection['projected_gain']:,.2f}"



                ),



            ]



        )







    # --------------------------------------------------------



    # News



    # --------------------------------------------------------







    news = market_context.get("news", {})







    company_news = news.get("company", {})



    market_news = news.get("market", [])







    if company_news:







        lines.extend(



            [



                "",



                "RECENT COMPANY NEWS",



            ]



        )







        for symbol, articles in company_news.items():







            lines.append(



                f"{symbol} recent headlines:"



            )







            for article in articles:







                headline = article.get(



                    "headline",



                    "",



                )







                summary = article.get(



                    "summary",



                    "",



                )







                lines.append(



                    f"- {headline}"



                )







                if summary:



                    lines.append(



                        f"  {summary[:200]}"



                    )







    if market_news:







        lines.extend(



            [



                "",



                "GENERAL MARKET NEWS",



            ]



        )







        for article in market_news:







            lines.append(



                f"- {article.get('headline', '')}"



            )







    return "\n".join(lines)











# ============================================================



# LLM ANALYSIS     (Only LLM Call)(PROBLEM 1)



# ============================================================







def get_analysis(prompt: str) -> str:



    """



    Send exactly ONE request to the LLM.



    """







    client = get_llm_client()







    response = client.chat.completions.create(



        model=LLM_MODEL,



        messages=[



            {



                "role": "system",



                "content": (



                    "You are a financial analysis assistant. "



                    "Follow the requested output structure."



                ),



            },



            {



                "role": "user",



                "content": prompt,



            },



        ],



        max_tokens=1200,



    )







    result = response.choices[0].message.content or ""



    print("\n========== LLM RAW RESPONSE ==========")



    print(result)



    print("======================================\n")







    return result











# ============================================================



# OUTPUT PARSING



# ============================================================







def clean_text(text: str) -> str:



    """



    Normalize whitespace.



    """







    return " ".join(text.split())











def parse_output(text: str) -> dict:
    """Convert the LLM structured response into the API response format."""
    sections = {
        "analysis_short": "",
        "analysis_detailed": "",
        "positives": [],
        "negatives": [],
        "next_steps": [],
    }

    current_section = None

    for raw_line in text.splitlines():
        line = raw_line.strip()
        if not line:
            continue

        normalized = line.strip("*").strip()

        if "Analysis (Short Summary)" in normalized:
            current_section = "analysis_short"
            continue

        if "Analysis (Detailed)" in normalized:
            current_section = "analysis_detailed"
            continue

        if "Suggestions" in normalized:
            current_section = None
            continue

        if normalized.startswith("Positives:"):
            current_section = "positives"
            continue

        if normalized.startswith("Negatives:"):
            current_section = "negatives"
            continue

        if normalized.startswith("Next Steps"):
            current_section = "next_steps"
            continue

        if current_section in ("analysis_short", "analysis_detailed"):
            sections[current_section] += (
                " " + line if sections[current_section] else line
            )
        elif current_section in ("positives", "negatives", "next_steps"):
            cleaned = re.sub(r"^[-*\\\d.\s]+", "", line).strip()
            if cleaned:
                sections[current_section].append(clean_text(cleaned))

    sections["analysis_short"] = clean_text(sections["analysis_short"])
    sections["analysis_detailed"] = clean_text(sections["analysis_detailed"])

    return sections


def save_analysis_to_memory(



    question: str,



    answer: str,



    conversation_id: str,



):



    """



    Save the interaction to long-term memory.







    Memory failure should not destroy the



    completed financial analysis.



    """







    try:







        store_qa(



            question=question,



            answer=answer,



            conversation_id=conversation_id,



            feature="feature1",



        )







    except Exception as exc:







        print(



            f"[Memory] Failed to store analysis: {exc}"



        )











# ============================================================



# FEATURE 1 ORCHESTRATOR (Main fn)



# ============================================================







def run_feature1_analysis(



    user_question: str,



    conversation_id: str,



    current_params: Optional[DashboardParams] = None,



    market_context: Optional[dict] = None,



) -> str:



    """



    Main Feature 1 pipeline.







    Flow:







    1. Retrieve memory



    2. Get financial forecast



    3. Build prompt



    4. Call LLM once



    5. Store result



    6. Return analysis



    """







    # --------------------------------------------------------



    # 1. Default dashboard parameters (PROBLEM 2)



    # --------------------------------------------------------







    if current_params is None:



        current_params = DashboardParams()







    # --------------------------------------------------------



    # 2. Retrieve memory



    # --------------------------------------------------------







    memory_context = get_f1_memory_context(



        conversation_id=conversation_id,



        query=user_question,



    )







    # --------------------------------------------------------



    # 3. Get forecast



    # --------------------------------------------------------







    forecast_context = get_forecast_context(



        params=current_params,



    )







    # --------------------------------------------------------



    # 4. Build prompt



    # --------------------------------------------------------







    prompt = build_analysis_prompt(



        user_question=user_question,



        forecast_context=forecast_context,



        current_params=current_params,



        memory_context=memory_context,



        market_context=market_context,



    )







    # --------------------------------------------------------



    # 5. Call LLM ONCE



    # --------------------------------------------------------







    result = get_analysis(prompt)







    # --------------------------------------------------------



    # 6. Store memory



    # --------------------------------------------------------







    save_analysis_to_memory(



        question=user_question,



        answer=result,



        conversation_id=conversation_id,



    )







    return result











# ============================================================



# FASTAPI ENDPOINT



# ============================================================







@app.post("/analyze")



def analyze(request: QuestionRequest):







    try:







        conversation_id = (



            request.conversation_id



            or "F1_session"



        )







        analysis = run_feature1_analysis(



            user_question=request.question,



            conversation_id=conversation_id,



            current_params=request.dashboard,



        )







        return parse_output(analysis)







    except Exception as exc:







        print(



            f"[Feature 1] Analysis failed: {exc}"



        )







        raise HTTPException(



            status_code=500,



            detail="Financial analysis failed.",



        )