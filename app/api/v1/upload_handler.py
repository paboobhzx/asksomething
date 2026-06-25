from __future__ import annotations

import base64
from io import BytesIO
import json
import os
import re
import unicodedata
import uuid

import boto3
from pypdf import PdfReader

from shared.config import load_upload_config
from shared.logging import get_logger, with_request_id

PREVIEW_LIMIT = 6000

config = load_upload_config()
logger = get_logger(__name__)
_s3 = boto3.client("s3", region_name=config.region)


def lambda_handler(event: dict[str, object], _context: object) -> dict[str, object]:
    request_id = str((event.get("requestContext") or {}).get("requestId") or uuid.uuid4())
    log = with_request_id(logger, request_id)
    try:
        body = json.loads(str(event.get("body") or "{}"))
        filename = body.get("filename")
        content_type = body.get("contentType") or "application/octet-stream"
        file_b64 = body.get("file")
        language = body.get("language") or "en"

        if not isinstance(filename, str) or not filename.strip():
            raise ValueError("filename is required")
        if not isinstance(file_b64, str) or not file_b64.strip():
            raise ValueError("file is required")
        if not isinstance(content_type, str) or not content_type.strip():
            content_type = "application/octet-stream"

        document_id = str(uuid.uuid4())
        safe_filename = os.path.basename(filename.strip())
        s3_key = f"uploads/{document_id}/{safe_filename}"
        file_bytes = base64.b64decode(file_b64)
        preview = _extract_preview(file_bytes, safe_filename, content_type)
        detected_language, language_confidence = _detect_language(preview)
        metadata_language = detected_language if detected_language != "unknown" else str(language)

        _s3.put_object(
            Bucket=config.upload_bucket_name,
            Key=s3_key,
            Body=file_bytes,
            ContentType=content_type,
            Metadata={
                "document-id": document_id,
                "language": metadata_language,
                "detected-language": detected_language,
                "language-confidence": str(language_confidence),
                "original-filename": _metadata_value(safe_filename),
            },
        )

        return _response(
            200,
            {
                "documentId": document_id,
                "bucket": config.upload_bucket_name,
                "s3Key": s3_key,
                "detectedLanguage": detected_language,
                "languageConfidence": language_confidence,
                "preview": preview,
                "message": "Upload successful.",
            },
        )
    except ValueError as exc:
        log.warning("validation_error", error=str(exc))
        return _response(400, {"error": {"code": "validation_error", "message": str(exc)}})
    except Exception as exc:  # noqa: BLE001
        log.error("upload_error", error=str(exc), exc_info=True)
        return _response(502, {"error": {"code": "upload_error", "message": "Upload failed"}})


def _response(status: int, body: dict[str, object]) -> dict[str, object]:
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json", "Access-Control-Allow-Origin": "*"},
        "body": json.dumps(body),
    }


def _metadata_value(value: str) -> str:
    normalized = unicodedata.normalize("NFKD", value)
    ascii_value = normalized.encode("ascii", "ignore").decode("ascii").strip()
    return ascii_value[:1024] or "upload"


def _extract_preview(file_bytes: bytes, filename: str, content_type: str) -> str:
    lower_name = filename.lower()
    if content_type == "application/pdf" or lower_name.endswith(".pdf"):
        return _extract_pdf_text(file_bytes)
    if _is_text_like(content_type, lower_name):
        return _decode_text(file_bytes)[:PREVIEW_LIMIT]
    return ""


def _extract_pdf_text(file_bytes: bytes) -> str:
    try:
        reader = PdfReader(BytesIO(file_bytes))
        pages: list[str] = []
        for page in reader.pages[:8]:
            pages.append(page.extract_text() or "")
            if sum(len(item) for item in pages) >= PREVIEW_LIMIT:
                break
        return "\n\n".join(item.strip() for item in pages if item.strip())[:PREVIEW_LIMIT]
    except Exception:  # noqa: BLE001
        return ""


def _is_text_like(content_type: str, lower_name: str) -> bool:
    return (
        content_type.startswith("text/")
        or lower_name.endswith(".md")
        or lower_name.endswith(".txt")
        or lower_name.endswith(".csv")
        or lower_name.endswith(".json")
        or lower_name.endswith(".html")
    )


def _decode_text(file_bytes: bytes) -> str:
    for encoding in ("utf-8", "utf-16", "latin-1"):
        try:
            return file_bytes.decode(encoding)
        except UnicodeDecodeError:
            continue
    return ""


def _detect_language(text: str) -> tuple[str, float]:
    words = re.findall(r"[a-zA-ZÀ-ÿ']+", text.lower())
    if len(words) < 8:
        return "unknown", 0.0

    stopwords = {
        "en": {
            "the",
            "and",
            "that",
            "this",
            "with",
            "from",
            "for",
            "are",
            "is",
            "of",
            "to",
            "in",
        },
        "pt": {
            "que",
            "para",
            "com",
            "uma",
            "por",
            "como",
            "mais",
            "dos",
            "das",
            "não",
            "de",
            "em",
        },
        "es": {
            "que",
            "para",
            "con",
            "una",
            "por",
            "como",
            "más",
            "los",
            "las",
            "del",
            "de",
            "en",
        },
    }

    scores = {
        language: sum(1 for word in words if word in language_stopwords)
        for language, language_stopwords in stopwords.items()
    }
    language, score = max(scores.items(), key=lambda item: item[1])
    if score == 0:
        return "unknown", 0.0
    return language, round(score / max(len(words), 1), 3)
