from __future__ import annotations

import json
import os
import uuid

import boto3

from .adapters.bedrock_adapter import BedrockAdapter
from .domain.models import AskFilters
from .repositories.query_history_repository import DynamoDBQueryHistoryRepository
from .services.ask_service import AskService
from shared.config import load_config
from shared.logging import get_logger, with_request_id
from v1.domain.errors import AskError, ValidationError

config = load_config()
logger = get_logger(__name__)

_bedrock = boto3.client("bedrock-agent-runtime", region_name=config.region)
_bedrock_runtime = boto3.client("bedrock-runtime", region_name=config.region)
_ddb = boto3.resource("dynamodb", region_name=config.region)
_s3 = boto3.client("s3", region_name=config.region)
_upload_bucket_name = os.environ.get("UPLOAD_BUCKET_NAME", "")

_kb_adapter = BedrockAdapter(
    agent_runtime=_bedrock,
    runtime=_bedrock_runtime,
    knowledge_base_id=config.knowledge_base_id,
    model_id=config.model_id,
)
_history_repo = DynamoDBQueryHistoryRepository(table=_ddb.Table(config.query_history_table))
_service = AskService(kb=_kb_adapter, llm=_kb_adapter, history=_history_repo, model_id=config.model_id)


def lambda_handler(event: dict[str, object], _context: object) -> dict[str, object]:
    request_id = str((event.get("requestContext") or {}).get("requestId") or uuid.uuid4())
    log = with_request_id(logger, request_id)
    attachments: list[dict[str, object]] | None = None
    try:
        body = json.loads(str(event.get("body") or "{}"))
        question = body.get("question")
        session_id = body.get("session_id")
        filters = _parse_filters(body.get("filters"))
        attachments = _extract_attachments(body.get("attachments"))
        if not isinstance(question, str) or not question.strip():
            raise ValidationError("question is required")
        result = _service.ask(
            question=question.strip(),
            session_id=session_id if isinstance(session_id, str) else None,
            filters=filters,
            attachments=attachments,
        )
        return _response(200, result.to_dict())
    except ValidationError as exc:
        log.warning("validation_error", error=str(exc))
        return _response(400, {"error": {"code": "validation_error", "message": str(exc)}})
    except AskError as exc:
        log.error("ask_error", error=str(exc))
        return _response(502, {"error": {"code": "ask_error", "message": str(exc)}})
    except Exception as exc:  # noqa: BLE001
        log.error("unhandled_error", error=str(exc), exc_info=True)
        return _response(500, {"error": {"code": "internal_error", "message": "An internal error occurred"}})
    finally:
        _delete_uploaded_attachments(attachments, log)


def _parse_filters(raw_filters: object) -> AskFilters | None:
    if raw_filters is None:
        return None
    if not isinstance(raw_filters, dict):
        raise ValidationError("filters must be an object")

    tags = raw_filters.get("tags", [])
    if not isinstance(tags, list) or any(not isinstance(item, str) for item in tags):
        raise ValidationError("filters.tags must be a list of strings")

    date_from = raw_filters.get("date_from")
    if date_from is not None and not isinstance(date_from, str):
        raise ValidationError("filters.date_from must be a string")

    date_to = raw_filters.get("date_to")
    if date_to is not None and not isinstance(date_to, str):
        raise ValidationError("filters.date_to must be a string")

    min_score = raw_filters.get("min_score")
    if min_score is not None and not isinstance(min_score, (int, float)):
        raise ValidationError("filters.min_score must be a number")

    return AskFilters(
        tags=tags,
        date_from=date_from,
        date_to=date_to,
        min_score=float(min_score) if min_score is not None else None,
    )


def _response(status: int, body: dict[str, object]) -> dict[str, object]:
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json", "Access-Control-Allow-Origin": "*"},
        "body": json.dumps(body),
    }


def _extract_attachments(raw_attachments: object) -> list[dict[str, object]] | None:
    if not isinstance(raw_attachments, list):
        return None

    attachments: list[dict[str, object]] = []
    for item in raw_attachments:
        if isinstance(item, dict):
            attachments.append(item)

    return attachments or None


def _delete_uploaded_attachments(attachments: list[dict[str, object]] | None, log: object) -> None:
    if not attachments or not _upload_bucket_name:
        return

    for attachment in attachments:
        s3_key = attachment.get("s3Key")
        if not isinstance(s3_key, str) or not s3_key.startswith("uploads/"):
            continue
        try:
            _s3.delete_object(Bucket=_upload_bucket_name, Key=s3_key)
        except Exception as exc:  # noqa: BLE001
            log.warning("attachment_cleanup_failed", s3_key=s3_key, error=str(exc))
