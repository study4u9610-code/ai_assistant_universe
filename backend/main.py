import os
from typing import Any, Dict, List, Literal, Optional

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from services.ai_clients import call_openai_compatible, test_endpoint
from services.prompts import get_system_prompt

load_dotenv()

app = FastAPI(title="AI Assistant Universe Backend", version="2.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

ASSISTANT_CONFIG_STORE: Dict[str, Dict[str, Any]] = {}


class LocalConfig(BaseModel):
    enabled: bool = True
    base_url: str = Field(default_factory=lambda: os.getenv("DEFAULT_LOCAL_BASE_URL", "http://127.0.0.1:11434/v1"))
    model: str = Field(default_factory=lambda: os.getenv("DEFAULT_LOCAL_MODEL", "qwen2.5:7b"))
    timeout_seconds: float = Field(default_factory=lambda: float(os.getenv("LOCAL_TIMEOUT_SECONDS", "25")))


class CloudConfig(BaseModel):
    enabled: bool = False
    provider: str = Field(default_factory=lambda: os.getenv("CLOUD_PROVIDER", "openai_compatible"))
    base_url: str = Field(default_factory=lambda: os.getenv("CLOUD_BASE_URL", "https://api.openai.com/v1"))
    api_key: Optional[str] = None
    model: str = Field(default_factory=lambda: os.getenv("DEFAULT_CLOUD_MODEL", "gpt-4o-mini"))
    timeout_seconds: float = Field(default_factory=lambda: float(os.getenv("CLOUD_TIMEOUT_SECONDS", "30")))


class ChatHistoryItem(BaseModel):
    role: Literal["user", "assistant"]
    content: str


class ChatRequest(BaseModel):
    assistant_id: Literal["JARVIS", "SPIDEY", "ULTRON", "NOVA"] = "JARVIS"
    message: str = Field(..., min_length=1)
    mode: Literal["local", "cloud", "hybrid"] = "hybrid"
    history: List[ChatHistoryItem] = Field(default_factory=list)
    local_config: Optional[LocalConfig] = None
    cloud_config: Optional[CloudConfig] = None


class ChatResponse(BaseModel):
    assistant_id: str
    reply: str
    source: Literal["local", "cloud"]
    warning: Optional[str] = None


class TestEndpointRequest(BaseModel):
    base_url: str
    model: str
    api_key: Optional[str] = None
    timeout_seconds: float = 10.0


class AssistantConfigureRequest(BaseModel):
    assistant_id: Literal["JARVIS", "SPIDEY", "ULTRON", "NOVA"]
    preferred_mode: Literal["local", "cloud", "hybrid"] = "hybrid"
    custom_prompt_suffix: Optional[str] = None


@app.get("/health")
async def health() -> Dict[str, Any]:
    env_cloud_key_present = bool(os.getenv("CLOUD_API_KEY", "").strip())
    return {
        "status": "ok",
        "version": "2.0.0",
        "cloud_env_key_configured": env_cloud_key_present,
    }


@app.post("/assistant/configure")
async def configure_assistant(req: AssistantConfigureRequest) -> Dict[str, Any]:
    ASSISTANT_CONFIG_STORE[req.assistant_id] = req.model_dump()
    return {"status": "saved", "config": ASSISTANT_CONFIG_STORE[req.assistant_id]}


@app.post("/settings/test-local")
async def test_local(req: TestEndpointRequest) -> Dict[str, Any]:
    return await test_endpoint(
        base_url=req.base_url,
        model=req.model,
        timeout_seconds=req.timeout_seconds,
        api_key=None,
    )


@app.post("/settings/test-cloud")
async def test_cloud(req: TestEndpointRequest) -> Dict[str, Any]:
    key = (req.api_key or os.getenv("CLOUD_API_KEY") or "").strip()
    if not key:
        return {"ok": False, "error": "Cloud API key is missing on backend or request."}
    return await test_endpoint(
        base_url=req.base_url,
        model=req.model,
        timeout_seconds=req.timeout_seconds,
        api_key=key,
    )


@app.post("/chat", response_model=ChatResponse)
async def chat(req: ChatRequest) -> ChatResponse:
    assistant_id = req.assistant_id.upper()
    saved_cfg = ASSISTANT_CONFIG_STORE.get(assistant_id, {})
    system_prompt = get_system_prompt(assistant_id)
    suffix = (saved_cfg.get("custom_prompt_suffix") or "").strip()
    if suffix:
        system_prompt = f"{system_prompt}\nAdditional preference: {suffix}"

    messages: List[Dict[str, str]] = [{"role": "system", "content": system_prompt}]
    for item in req.history[-12:]:
        messages.append({"role": item.role, "content": item.content})
    messages.append({"role": "user", "content": req.message})

    local_cfg = req.local_config or LocalConfig()
    cloud_cfg = req.cloud_config or CloudConfig()
    cloud_key = (cloud_cfg.api_key or os.getenv("CLOUD_API_KEY") or "").strip()

    async def try_local() -> str:
        if not local_cfg.enabled:
            raise RuntimeError("Local AI is disabled.")
        return await call_openai_compatible(
            base_url=local_cfg.base_url,
            model=local_cfg.model,
            messages=messages,
            timeout_seconds=local_cfg.timeout_seconds,
            api_key=None,
        )

    async def try_cloud() -> str:
        if not cloud_cfg.enabled and req.mode == "cloud":
            raise RuntimeError("Cloud AI is disabled.")
        if not cloud_key:
            raise RuntimeError("Cloud API key is not configured.")
        return await call_openai_compatible(
            base_url=cloud_cfg.base_url,
            model=cloud_cfg.model,
            messages=messages,
            timeout_seconds=cloud_cfg.timeout_seconds,
            api_key=cloud_key,
        )

    if req.mode == "local":
        try:
            reply = await try_local()
            return ChatResponse(assistant_id=assistant_id, reply=reply, source="local")
        except Exception as exc:
            raise HTTPException(status_code=503, detail=f"Local AI unavailable: {exc}")

    if req.mode == "cloud":
        try:
            reply = await try_cloud()
            return ChatResponse(assistant_id=assistant_id, reply=reply, source="cloud")
        except Exception as exc:
            raise HTTPException(status_code=503, detail=f"Cloud AI unavailable: {exc}")

    local_err: Optional[str] = None
    try:
        reply = await try_local()
        return ChatResponse(assistant_id=assistant_id, reply=reply, source="local")
    except Exception as exc:
        local_err = str(exc)

    try:
        reply = await try_cloud()
        return ChatResponse(
            assistant_id=assistant_id,
            reply=reply,
            source="cloud",
            warning=f"Fell back to Cloud AI ({local_err})",
        )
    except Exception as cloud_exc:
        raise HTTPException(
            status_code=503,
            detail=f"Hybrid routing failed. Local: {local_err} | Cloud: {cloud_exc}",
        )
