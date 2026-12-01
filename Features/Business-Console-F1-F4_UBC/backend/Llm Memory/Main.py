import json
import time
import ollama

from memory_store import (
    store_qa,
    get_relevant_summaries,
    get_shared_collection,
    load_session_summaries,
    get_active_short_term_buffer,
)

MODEL = "qwen2.5"

AGENT_NAME = "llm1"  # used as the conversation_id
shared_memory = get_shared_collection()

SYSTEM_PROMPT = """
You are a helpful assistant.

You must ALWAYS output in exactly this format:

[SECTION ANSWER]
<answer>

Rules:
- Do NOT add anything before or after the format
- Only place the response under each section
"""


def ask_llm(prompt, memory_context=""):
    final_prompt = f"""
Relevant past conversations:
{memory_context}

Current question:
{prompt}
""".strip()

    response = ollama.chat(
        model=MODEL,
        messages=[
            {"role": "system", "content": SYSTEM_PROMPT},
            {"role": "user", "content": final_prompt},
        ],
    )
    return response["message"]["content"]


def strip_format(reply: str) -> str:
    """Remove the [SECTION ANSWER] wrapper so memory stores clean answers."""
    return reply.replace("[SECTION ANSWER]", "").strip()


def load_question():
    with open("input.json", "r", encoding="utf-8") as f:
        data = json.load(f)
    return data.get("question", "")


def build_memory_context(question: str) -> str:
    # 1. Short-term running summary (short_term_summaries.json)
    session_state = load_session_summaries()
    running_summary = session_state.get("summaries", {}).get(AGENT_NAME, "")

    # 2. Short-term verbatim buffer (unsummarized turns, max 4 at this point)
    active_buffer = get_active_short_term_buffer(AGENT_NAME, collection=shared_memory)
    verbatim_text = "\n\n".join(item[1] for item in active_buffer)
    buffer_ids = [item[0] for item in active_buffer]

    # 3. Long-term: cluster summary + unconsolidated items for the best cluster.
    #    exclude_ids stops the same turns showing up twice (buffer + long-term).
    long_term = get_relevant_summaries(
        question,
        collection=shared_memory,
        exclude_ids=buffer_ids,
    )

    parts = []
    if running_summary:
        parts.append(f"Running summary of current conversation:\n{running_summary}")
    if verbatim_text:
        parts.append(f"Most recent verbatim conversation turns:\n{verbatim_text}")
    if long_term:
        parts.append("Relevant long-term memories:\n" + "\n\n".join(long_term))

    return "\n\n".join(parts)


def main():
    user = load_question()

    if not user:
        print("No question found in input.json")
        return

    print("Question:")
    print(user)

    start = time.time()
    memory_text = build_memory_context(user)
    print(f"Memory build: {time.time() - start:.2f}s")
    print(memory_text)

    start = time.time()
    reply = ask_llm(user, memory_text)
    print(f"LLM response: {time.time() - start:.2f}s")

    start = time.time()
    # store_qa also triggers short-term and long-term consolidation
    shared_cluster = store_qa(
        user,
        strip_format(reply),
        conversation_id=AGENT_NAME,
        collection=shared_memory,
    )
    print(f"Saved shared cluster: {shared_cluster}")
    print(f"Store QA: {time.time() - start:.2f}s")

    print("\nAssistant:")
    print(reply)


if __name__ == "__main__":
    main()