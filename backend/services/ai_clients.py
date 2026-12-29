from typing import Any, Dict, List, Optional
import httpx


async def call_openai_compatible(
    base_url: str,
    model: str,
    messages: List[Dict[str, str]],
    timeout_seconds: float = 25.0,
    api_key: Optional[str] = None,
) -> str:
    url = base_url.rstrip("/") + "/chat/completions"
    headers: Dict[str, str] = {"Content-Type": "application/json"}
    if api_key:
        headers["Authorization"] = f"Bearer {api_key}"

    payload: Dict[str, Any] = {
        "model": model,
        "messages": messages,
        "temperature": 0.6,
    }

    async with httpx.AsyncClient(timeout=timeout_seconds) as client:
        resp = await client.post(url, json=payload, headers=headers)
        resp.raise_for_status()
        data = resp.json()

    choices = data.get("choices") or []
    if not choices:
        raise ValueError("Empty choices returned by LLM endpoint.")
    content = (choices[0].get("message") or {}).get("content")
    if not content:
        raise ValueError("Empty message content returned by LLM endpoint.")
    return content.strip()


async def test_endpoint(
    base_url: str,
    model: str,
    timeout_seconds: float = 10.0,
    api_key: Optional[str] = None,
) -> Dict[str, Any]:
    try:
        reply = await call_openai_compatible(
            base_url=base_url,
            model=model,
            messages=[{"role": "user", "content": "Reply with OK"}],
            timeout_seconds=timeout_seconds,
            api_key=api_key,
        )
        return {"ok": True, "sample_reply": reply}
    except Exception as exc:
        return {"ok": False, "error": str(exc)}
