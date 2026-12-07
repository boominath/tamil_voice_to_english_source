import os
from functools import lru_cache
from typing import Literal

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from openai import OpenAI

app = FastAPI(title="Tamil Voice to English API", version="1.0.0")

# For production, restrict this to your app's web/admin origins if applicable.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["POST", "GET"],
    allow_headers=["*"],
)

@lru_cache(maxsize=1)
def get_openai_client() -> OpenAI:
    api_key = os.environ.get("OPENAI_API_KEY")
    if not api_key:
        raise HTTPException(status_code=503, detail="Server AI key is not configured.")
    return OpenAI(api_key=api_key)

class TranslationRequest(BaseModel):
    text: str = Field(min_length=1, max_length=6000)
    tone: Literal[
        "Polite & professional",
        "Simple & natural",
        "Formal business English",
        "Friendly & casual",
    ] = "Polite & professional"

class TranslationResponse(BaseModel):
    translation: str

@app.get("/health")
def health():
    return {"status": "ok"}

@app.post("/translate", response_model=TranslationResponse)
def translate(request: TranslationRequest):
    client = get_openai_client()
    try:
        response = client.responses.create(
            model=os.environ.get("OPENAI_MODEL", "gpt-4.1-mini"),
            instructions=(
                "You are an expert Tamil-to-English translator and English editor. "
                "Translate the user's Tamil speech into accurate, natural English. "
                "Understand colloquial spoken Tamil, code-switching, implied politeness, "
                "and context. Correct grammar, spelling, punctuation, and word order. "
                "Preserve the original meaning; do not add facts or invent details. "
                "Do not explain the translation. Return only the final English text. "
                f"Tone: {request.tone}."
            ),
            input=request.text,
        )
        result = response.output_text.strip()
        if not result:
            raise ValueError("Empty response from AI")
        return TranslationResponse(translation=result)
    except Exception as exc:
        # Do not expose secrets or internal provider details to the mobile client.
        print(f"Translation error: {type(exc).__name__}: {exc}")
        raise HTTPException(status_code=502, detail="AI translation is temporarily unavailable. Please try again.") from exc
