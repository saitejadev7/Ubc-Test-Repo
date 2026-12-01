import json
import os
import re
import sys
from pathlib import Path

from fastapi import Body, FastAPI, HTTPException
from groq import Groq


# ============================================================
# PATH / CONFIGURATION (PROBLEM 1)
# ============================================================

MEMORY_DIR = Path(__file__).resolve().parents[1] / "Llm Memory"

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


app = FastAPI()

BASE_DIR = Path(__file__).resolve().parent.parent

INPUT_FILE = BASE_DIR / "Llama Input" / "Feature_2_input.json"
OUTPUT_FILE_REPORT = BASE_DIR / "Llama Output" / "Feature_2_output.json"
OUTPUT_FILE_QA = BASE_DIR / "Llama Output" / "Feature_2_Qoutput.json"

MEMORY_THRESHOLD = 0.65
DEFAULT_CONVERSATION_ID = "F2"
DEFAULT_SESSION_ID = "F2_session"
DEFAULT_QUERY = "Overall financial report overview and spending analysis"

GROQ_MODEL = "openai/gpt-oss-120b"
GROQ_MAX_TOKENS = 1500

client = Groq(api_key=os.environ.get("GROQ_API_KEY"))


# ============================================================
# MEMORY(PROBLEM 2)
# ============================================================

def _load_running_summary(conversation_id: str) -> str:
    """Load the current conversation's running summary."""

    try:
        session_state = load_session_summaries()
        return session_state.get("summaries", {}).get(conversation_id, "")
    except Exception as e:
        print(f"[F2 memory] Failed to load session summaries: {e}")
        return ""


def _load_active_conversation(conversation_id: str, shared_memory) -> str:
    """Load the most recent unsummarized conversation turns."""

    try:
        active_buffer = get_active_short_term_buffer(
            conversation_id,
            collection=shared_memory,
        )

        if active_buffer:
            return "\n\n".join(
                item[1]
                for item in active_buffer
                if len(item) > 1
            )
    except Exception as e:
        print(f"[F2 memory] Failed to load active short-term buffer: {e}")

    return ""


def _load_long_term_memory(query: str, shared_memory, threshold: float): #PROBLEM 3(CLUSTER LOGIC BLOCK)
    """Load long-term memories only when the query passes the similarity gate."""

    summaries = []

    if not query:
        return summaries

    cluster_id = None
    similarity = 0.0

    try:
        cluster_id, similarity = find_best_cluster(query)
    except Exception as e:
        print(f"[F2 memory] Failed to find best cluster: {e}")

    if cluster_id and similarity >= threshold:
        print(
            f"[F2 memory] Cluster {cluster_id} similarity "
            f"({similarity:.4f}) >= threshold ({threshold:.4f}). "
            "Including long-term memory."
        )

        try:
            summaries = get_relevant_summaries_for_cluster(
                cluster_id,
                collection=shared_memory,
            )
        except Exception as e:
            print(f"[F2 memory] Failed to retrieve long-term memory: {e}")
    else:
        score_str = f"{similarity:.4f}" if cluster_id else "N/A"
        print(
            f"[F2 memory] Best cluster similarity ({score_str}) "
            f"< threshold ({threshold:.4f}). "
            "Skipping long-term memory."
        )

    return summaries


def _build_memory_blocks(running_summary: str, verbatim_text: str, summaries) -> list: #(MEMORY FORMATTING PROBLEM 4)
    """Convert individual memory sources into prompt-ready blocks."""

    memory_blocks = []

    if running_summary:
        memory_blocks.append(
            f"Running summary of current conversation:\n{running_summary}"
        )

    if verbatim_text:
        memory_blocks.append(
            f"Most recent verbatim conversation turns:\n{verbatim_text}"
        )

    if summaries:
        memory_blocks.append(
            "Relevant long-term memories:\n" + "\n\n".join(summaries)
        )

    return memory_blocks


def get_f2_memory_context(                                          #(MEMORY RETRIEVAL)
    conversation_id: str = DEFAULT_CONVERSATION_ID,
    query: str = "",
    threshold: float = MEMORY_THRESHOLD,
) -> str:
    """Assemble memory context for Feature 2.

    Feature 2 uses the shared memory store, but keeps its own similarity gate so
    the prompt only receives long-term memories when the current query is close
    enough to an existing cluster.
    """

    shared_memory = get_shared_collection()

    running_summary = _load_running_summary(conversation_id)
    verbatim_text = _load_active_conversation(
        conversation_id,
        shared_memory,
    )
    summaries = _load_long_term_memory(
        query,
        shared_memory,
        threshold,
    )

    memory_blocks = _build_memory_blocks(
        running_summary,
        verbatim_text,
        summaries,
    )

    return "\n\n".join(memory_blocks).strip()


# ============================================================
# INPUT / FILE HANDLING
# ============================================================

def load_input():
    """Load Feature 2 input JSON."""

    try:
        with open(INPUT_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        print(f"❌ File not found: {INPUT_FILE}")
        return None
    except json.JSONDecodeError:
        print("❌ Invalid JSON format")
        return None


def save_output(raw_text, output_path):
    """Parse LLM output and save the structured result."""

    parsed = parse_llm_output(raw_text)

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(parsed, f, indent=2)

    print(f"💾 Saved structured output to {output_path}")


# ============================================================
# LLM OUTPUT PARSER
# ============================================================

SECTION_PATTERN = (
    r"^\s*\[SECTION:\s*([^\]\r\n]+?)\s*\]\s*\r?\n"
    r"(.*?)(?=^\s*\[SECTION:|\Z)"
)


def _extract_sections(text):
    """Extract plain or markdown-decorated [SECTION: ...] blocks."""

    normalized_text = text.replace("**", "")

    matches = re.findall(
        SECTION_PATTERN,
        normalized_text,
        re.DOTALL | re.IGNORECASE | re.MULTILINE,
    )

    return {
        name.strip().lower(): content.strip()
        for name, content in matches
    }


def _extract_goals(goals_raw: str):
    """Convert goal lines into a list."""

    if not goals_raw:
        return []

    return [
        re.sub(
            r"^[*\-•d.\s]*",
            "",
            line,
        ).strip()
        for line in goals_raw.split("\n")
        if line.strip()
    ]


def _extract_bullets(text):
    """Convert bullet-style text into a clean list."""

    return [
        re.sub(
            r"^[*\-•]\s*",
            "",
            line,
        ).strip()
        for line in text.split("\n")
        if line.strip()
    ]


def _extract_health_score(health_raw: str):
    """Extract the first 2-3 digit health score."""

    match = re.search(r"\b(\d{2,3})\b", health_raw)

    return {
        "score": int(match.group(1)) if match else None,
        "raw": health_raw.strip(),
    }


def _extract_alerts(alerts_raw: str):
    """Convert alert lines into a list."""

    alerts = []

    for line in alerts_raw.split("\n"):
        line = line.strip()

        if not line:
            continue

        line = re.sub(r"\*\*", "", line)
        alerts.append(line)

    return alerts


def _extract_recommended_actions(actions_raw: str):
    """Extract numbered recommended actions."""

    return [
        re.sub(
            r"^\d+\.\s*",
            "",
            line,
        ).strip()
        for line in actions_raw.split("\n")
        if re.match(r"^\d+\.", line.strip())
    ]


def _parse_qa_response(sections):
    """Build the structured Q&A response."""

    structured = {
        "answer": sections.get("answer", ""),
        "supporting_insights": _extract_bullets(
            sections.get("supporting_insights", "")
        ),
        "recommended_actions": _extract_recommended_actions(
            sections.get("recommended_actions", "")
        ),
        "summary": sections.get("summary", ""),
    }

    goals_raw = sections.get("goals", "")

    if goals_raw:
        structured["goals"] = _extract_goals(goals_raw)

    return structured


def _parse_report_response(sections):
    """Build the structured financial report response."""

    structured = {
        "summary": sections.get("summary", ""),
        "health_score": _extract_health_score(
            sections.get("health_score", "")
        ),
        "alerts": _extract_alerts(
            sections.get("alerts", "")
        ),
        "risks": _extract_bullets(
            sections.get("risks", "")
        ),
        "opportunities": _extract_bullets(
            sections.get("opportunities", "")
        ),
        "recommended_actions": _extract_recommended_actions(
            sections.get("recommended_actions", "")
        ),
        "spending_patterns": sections.get("spending_patterns", ""),
    }

    goals_raw = sections.get("goals", "")

    if goals_raw:
        structured["goals"] = _extract_goals(goals_raw)

    return structured


def parse_llm_output(text):
    """Parse the LLM response into the expected Feature 2 structure."""

    sections = _extract_sections(text)

    if any(
        section in sections
        for section in ("answer", "supporting_insights", "recommended_actions")
    ):
        return _parse_qa_response(sections)

    if not sections and text.strip():
        # Keep a usable answer visible if the model ignores the requested
        # section format instead of returning an empty chat response.
        return {"answer": text.strip(), "supporting_insights": []}

    return _parse_report_response(sections)


# ============================================================
# PROMPTS
# ============================================================

def _append_goal_instructions(prompt: str, goal: str) -> str:   #(PROBLEM 5 FN FOR DUPLICATE GOAL HANDLING)
    """Append the existing goal instructions to a prompt."""

    return prompt + f"""

[SECTION: GOALS]
- User goal: "{goal}"

Provide a structured response with TWO parts:

1. First line (NOT numbered):
- A few sentences describing the exact financial target required to achieve the goal
- Include specific numbers where possible (e.g. how much to save or reduce)

2. Then provide a numbered list of 3–5 actionable steps:
- Make a numbered list only (1., 2., 3., ...)
- Each step must directly contribute to achieving the target above
- One action per line
- Keep each line short and single-sentence
- Use the financial data to guide suggestions

"""


def _append_memory_instructions(prompt: str, memory_context: str) -> str:
    """Append relevant memory to a prompt when available."""

    if memory_context:
        prompt += f"""

RELEVANT PAST MEMORIES & CONVERSATIONS:

{memory_context}
"""

    return prompt


def build_report_prompt(data, memory_context: str = ""):
    goal = data.get("Goals", "").strip()
    has_goal = bool(goal)

    prompt = f"""
You are a financial analysis assistant.

INPUT JSON:

{json.dumps(data, indent=2)}

CRITICAL RULES:

- Only use provided data and inferred data
- Do NOT fabricate information
- Keep responses concise
- You MUST output sections exactly in this format: [SECTION: NAME]

Your task is to generate a full financial report.

Follow this EXACT format:

[SECTION: SUMMARY]
- Provide a short overview of the user's overall financial situation.
- Mention key figures like income, expenses, net cash flow, and general financial health if available.
- Keep it clear and easy to read.

[SECTION: HEALTH_SCORE]
- Explain the user's financial health score in simple terms.
- Include the score if provided.
- Briefly describe what the score indicates.

[SECTION: ALERTS]
- List any important financial alerts or warnings.
- Use bullet points for each alert.
- If no alerts exist, state that clearly.

[SECTION: SPENDING_PATTERNS]
- Summarize how the user spends money overall.
- Break down key spending categories in bullet points if available.
- Highlight any noticeable patterns.

[SECTION: RISKS]
- List potential financial risks based on the data.
- Keep each point short and direct.

[SECTION: OPPORTUNITIES]
- List areas where the user could improve their financial situation.
- Focus on practical and realistic improvements.

[SECTION: RECOMMENDED_ACTIONS]
- Provide a short list of helpful next steps.
- Keep actions clear and easy to follow.
- No need for strict ordering unless naturally obvious.
"""

    if has_goal:
        prompt = _append_goal_instructions(prompt, goal)

    return _append_memory_instructions(prompt, memory_context)


def build_qa_prompt(data, memory_context: str = ""):
    question = data.get("question", "").strip()
    goal = data.get("Goals", "").strip()
    has_goal = bool(goal)

    prompt = f"""
You are a financial assistant.

INPUT JSON:

{json.dumps(data, indent=2)}

QUESTION:

{question}

Your task:
- Answer the question using ONLY the provided data and inferred data
- Be concise and focused
- You MUST follow the exact output format below

STRICT OUTPUT FORMAT (DO NOT DEVIATE):

[SECTION: ANSWER]
- Direct answer to the question
- Include supporting numbers from the data
- Keep it under 5 sentences

[SECTION: SUPPORTING_INSIGHTS]
- Provide at least 2 bullet points
- If limited data, still extract relevant observations

[SECTION: RECOMMENDED_ACTIONS]
- Provide 4 clear next steps in regards to the question asked:
  1. Most urgent
  2. High impact
  3. Medium term
  4. Optional improvement

[SECTION: SUMMARY]
- Provide a summary of previous sections, keep it to around 1 paragraph, so 3 to 4 lines

"""

    if has_goal:
        prompt = _append_goal_instructions(prompt, goal)

    return _append_memory_instructions(prompt, memory_context)


def build_finance_prompt(req_dict: dict) -> str:
    """Build the correct report or Q&A prompt."""

    data = req_dict.get("data", req_dict) if isinstance(req_dict, dict) else req_dict

    question = (
        data.get("question", "").strip()
        if isinstance(data, dict)
        else ""
    )

    # Keep the original conversation-id selection behavior.
    conversation_id = (
        data.get("conversation_id")
        or data.get("user_id")
        or DEFAULT_CONVERSATION_ID
        if isinstance(data, dict)
        else DEFAULT_CONVERSATION_ID
    )

    query_str = question if question else DEFAULT_QUERY

    memory_context = get_f2_memory_context(
        conversation_id=conversation_id,
        query=query_str,
        threshold=MEMORY_THRESHOLD,
    )

    if question:
        return build_qa_prompt(
            data,
            memory_context=memory_context,
        )

    return build_report_prompt(
        data,
        memory_context=memory_context,
    )


# ============================================================
# GROQ
# ============================================================

def get_analysis(prompt):
    """Send the prompt to Groq and return the raw response."""

    response = client.chat.completions.create(
        model=GROQ_MODEL,
        messages=[
            {"role": "user", "content": prompt}
        ],
        max_tokens=GROQ_MAX_TOKENS,
    )

    return response.choices[0].message.content


# ============================================================
# SHARED FEATURE FLOW
# ============================================================

def _process_feature_2(data, conversation_id: str):
    """Run the common Feature 2 generation and persistence flow."""

    question = data.get("question", "").strip()
    has_question = bool(question)

    query_str = question if has_question else DEFAULT_QUERY

    prompt = build_finance_prompt(data)
    result = get_analysis(prompt)

    # Store memory turn after response generation.
    store_qa(
        question=query_str,
        answer=result,
        conversation_id=conversation_id,
        feature="F2",
    )

    output_path = (
        OUTPUT_FILE_QA
        if has_question
        else OUTPUT_FILE_REPORT
    )

    save_output(result, output_path)

    return result


# ============================================================
# FASTAPI
# ============================================================

@app.post("/pf/ai-insights")
def ai_insights(request: dict = Body(...)):
    # Accept both the Flutter payload (flat fields) and the older wrapped
    # {"data": {...}} payload used by the standalone Feature 2 client.
    data = request.get("data", request)
    if not isinstance(data, dict):
        raise HTTPException(status_code=422, detail="Request data must be an object.")

    conversation_id = data.get(
        "conversation_id",
        DEFAULT_SESSION_ID,
    )

    print("🔍 FastAPI /pf/ai-insights called...")

    result = _process_feature_2(
        data,
        conversation_id,
    )

    return parse_llm_output(result)


# ============================================================
# CLI
# ============================================================

def run():
    data = load_input()

    if not data:
        return

    conversation_id = data.get(
        "conversation_id",
        DEFAULT_SESSION_ID,
    )

    print("🔍 Generating financial summary...\n")

    result = _process_feature_2(
        data,
        conversation_id,
    )

    print(result)


# ============================================================
# ENTRY POINT
# ============================================================

if __name__ == "__main__":
    run()
