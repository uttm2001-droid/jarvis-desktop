"""Loopback-only local model bridge and explicitly approved desktop actions."""
from __future__ import annotations

import os
import platform
import subprocess
from pathlib import Path
import urllib.error
import urllib.request
from typing import Literal

from fastapi import FastAPI, HTTPException, Request
from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

HOST = os.getenv("JARVIS_HOST", "127.0.0.1")
PORT = int(os.getenv("JARVIS_PORT", "8765"))
OLLAMA_URL = os.getenv("OLLAMA_URL", "http://127.0.0.1:11434").rstrip("/")
MODEL = os.getenv("JARVIS_MODEL", "qwen2.5-coder:7b")
app = FastAPI(title="Jarvis Local Companion", version="0.1.0")
app.add_middleware(CORSMiddleware, allow_origins=["null", "http://127.0.0.1:8765", "http://localhost:8765"], allow_methods=["GET", "POST"], allow_headers=["content-type"])

class GenerateRequest(BaseModel):
    prompt: str = Field(min_length=1, max_length=40000)
    model: str | None = Field(default=None, max_length=120)

class ActionRequest(BaseModel):
    action: Literal["open_app", "type_text", "press_key", "screenshot"]
    app: str | None = Field(default=None, max_length=80)
    text: str | None = Field(default=None, max_length=2000)
    key: str | None = Field(default=None, max_length=40)
    approved: bool = False

ALLOWED_APPS = {"RobloxStudio": "com.roblox.RobloxStudio", "Chrome": "com.google.Chrome", "Safari": "com.apple.Safari", "Finder": "com.apple.finder", "TextEdit": "com.apple.TextEdit", "Calculator": "com.apple.calculator"}
ALLOWED_KEYS = {"ENTER": "enter", "TAB": "tab", "ESC": "esc", "SPACE": "space", "UP": "up", "DOWN": "down", "LEFT": "left", "RIGHT": "right", "CMD+S": "command+s", "CMD+Z": "command+z", "CMD+C": "command+c", "CMD+V": "command+v"}

@app.get("/")
def control_panel():
    return FileResponse(Path(__file__).with_name("index.html"))

@app.get("/desktop/preview.png")
def screenshot_preview():
    path = Path("/tmp/jarvis-desktop-preview.png")
    if not path.exists():
        raise HTTPException(404, "No screenshot has been captured yet")
    return FileResponse(path, media_type="image/png")

@app.middleware("http")
async def local_only(request: Request, call_next):
    client = request.client.host if request.client else ""
    if client not in {"127.0.0.1", "::1", "localhost", "testclient"}:
        raise HTTPException(403, "Jarvis accepts loopback requests only")
    return await call_next(request)

@app.get("/health")
def health():
    return {"ok": True, "model": MODEL, "platform": platform.system(), "desktop_controls": platform.system() == "Darwin"}

@app.post("/generate")
def generate(body: GenerateRequest):
    model = body.model or MODEL
    payload = ("Return only the complete replacement Luau source code. Do not wrap it in Markdown fences.\n\n" + body.prompt).encode()
    req = urllib.request.Request(f"{OLLAMA_URL}/api/generate", data=__import__("json").dumps({"model": model, "prompt": payload.decode(), "stream": False}).encode(), headers={"Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=300) as response:
            data = __import__("json").loads(response.read())
    except (urllib.error.URLError, TimeoutError) as exc:
        raise HTTPException(502, f"Could not reach local model at {OLLAMA_URL}: {exc}")
    return {"model": model, "response": data.get("response", "")}

@app.post("/desktop/action")
def desktop_action(body: ActionRequest):
    if not body.approved:
        return {"status": "approval_required", "action": body.action, "app": body.app, "text": body.text, "key": body.key}
    if platform.system() != "Darwin":
        raise HTTPException(501, "Desktop actions are currently implemented for macOS only")
    try:
        import pyautogui
        pyautogui.FAILSAFE = True
        if body.action == "open_app":
            if body.app not in ALLOWED_APPS:
                raise HTTPException(400, "Choose an app from the allowlist")
            subprocess.Popen(["open", "-b", ALLOWED_APPS[body.app]])
            return {"status": "opened", "app": body.app}
        if body.action == "type_text":
            if body.text is None:
                raise HTTPException(400, "Text is required")
            pyautogui.write(body.text, interval=0.01)
            return {"status": "typed", "characters": len(body.text)}
        if body.action == "press_key":
            if body.key not in ALLOWED_KEYS:
                raise HTTPException(400, "Choose an allowed key")
            pyautogui.hotkey(*ALLOWED_KEYS[body.key].split("+"))
            return {"status": "pressed", "key": body.key}
        if body.action == "screenshot":
            path = os.path.join("/tmp", "jarvis-desktop-preview.png")
            pyautogui.screenshot(path)
            return {"status": "captured", "path": path}
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(500, f"Desktop action failed. Check macOS permissions: {exc}")

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host=HOST, port=PORT)
