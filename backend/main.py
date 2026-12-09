import os

import requests
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="Tamil Voice to English API", version="2.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["POST", "GET"],
    allow_headers=["*"],
)


class TranslationRequest(BaseModel):
    text: str = Field(min_length=1, max_length=6000)


class TranslationResponse(BaseModel):
    translation: str


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/translate", response_model=TranslationResponse)
def translate(request: TranslationRequest):
    key = os.environ.get("AZURE_TRANSLATOR_KEY")
    region = os.environ.get("AZURE_TRANSLATOR_REGION")
    if not key or not region:
        raise HTTPException(
            status_code=503,
            detail="Azure Translator is not configured on the server.",
        )

    endpoint = os.environ.get(
        "AZURE_TRANSLATOR_ENDPOINT",
        "https://api.cognitive.microsofttranslator.com",
    ).rstrip("/")
    try:
        response = requests.post(
            f"{endpoint}/translate",
            params={"api-version": "3.0", "from": "ta", "to": "en"},
            headers={
                "Ocp-Apim-Subscription-Key": key,
                "Ocp-Apim-Subscription-Region": region,
                "Content-Type": "application/json",
            },
            json=[{"Text": request.text}],
            timeout=30,
        )
        response.raise_for_status()
    except requests.Timeout as exc:
        raise HTTPException(
            status_code=504,
            detail="Online translation timed out. Please try again.",
        ) from exc
    except requests.HTTPError as exc:
        status_code = exc.response.status_code if exc.response is not None else None
        print(f"Azure Translator returned HTTP {status_code}.")
        if status_code in (401, 403):
            detail = "Azure Translator key or region is incorrect."
        elif status_code == 429:
            detail = "Azure Translator quota is temporarily unavailable."
        else:
            detail = "Online translation is temporarily unavailable."
        raise HTTPException(status_code=502, detail=detail) from exc
    except requests.RequestException as exc:
        print(f"Azure Translator request failed: {type(exc).__name__}.")
        raise HTTPException(
            status_code=502,
            detail="Online translation is temporarily unavailable.",
        ) from exc

    try:
        data = response.json()
        translated = data[0]["translations"][0]["text"]
    except (ValueError, KeyError, IndexError, TypeError) as exc:
        raise HTTPException(
            status_code=502,
            detail="Online translation returned an invalid response.",
        ) from exc
    if not isinstance(translated, str) or not translated.strip():
        raise HTTPException(
            status_code=502,
            detail="Online translation returned an empty result.",
        )

    return TranslationResponse(translation=translated.strip())
