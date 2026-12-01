"""Shared Groq client helper for Feature 3 language-model tools."""
from __future__ import annotations

import os

from groq import Groq


MODEL = os.getenv("F3_GROQ_MODEL", "openai/gpt-oss-120b")


def complete(
    prompt: str,
    *,
    system: str = "You are a precise assistant for investment research tools.",
    temperature: float = 0,
    max_completion_tokens: int = 700,
    timeout: int = 30,
    json_mode: bool = False,
) -> str:
    """Run a single GPT-OSS completion; raises when credentials/API are unavailable."""
    api_key = os.getenv("GROQ_API_KEY")
    if not api_key:
        raise RuntimeError("GROQ_API_KEY is not configured")

    client = Groq(api_key=api_key, timeout=timeout)
    request = {
        "model": MODEL,
        "messages": [
            {"role": "system", "content": system},
            {"role": "user", "content": prompt},
        ],
        "temperature": temperature,
        "max_completion_tokens": max_completion_tokens,
    }
    if json_mode:
        request["response_format"] = {"type": "json_object"}
    response = client.chat.completions.create(**request)
    return (response.choices[0].message.content or "").strip()
