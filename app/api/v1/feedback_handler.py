from __future__ import annotations

import json
import uuid

import boto3

from shared.config import load_feedback_config
from shared.logging import get_logger, with_request_id

config = load_feedback_config()
logger = get_logger(__name__)
_ses = boto3.client("sesv2", region_name=config.region)


def lambda_handler(event: dict[str, object], _context: object) -> dict[str, object]:
    request_id = str((event.get("requestContext") or {}).get("requestId") or uuid.uuid4())
    log = with_request_id(logger, request_id)
    try:
        body = json.loads(str(event.get("body") or "{}"))
        message = body.get("message")
        page_url = body.get("page_url") or body.get("pageUrl") or ""
        subject = body.get("subject") or "asksomething website feedback"
        user_agent = (event.get("headers") or {}).get("user-agent", "")

        if not isinstance(message, str) or not message.strip():
            raise ValueError("message is required")
        if not isinstance(page_url, str):
            page_url = ""
        if not isinstance(subject, str) or not subject.strip():
            subject = "asksomething website feedback"

        response = _ses.send_email(
            FromEmailAddress=config.feedback_sender_email,
            Destination={"ToAddresses": [config.feedback_recipient_email]},
            Content={
                "Simple": {
                    "Subject": {"Data": subject.strip(), "Charset": "UTF-8"},
                    "Body": {
                        "Text": {
                            "Data": "\n".join(
                                [
                                    "asksomething feedback",
                                    "",
                                    f"Page: {page_url}",
                                    f"User-Agent: {user_agent}",
                                    "",
                                    message.strip(),
                                ]
                            ),
                            "Charset": "UTF-8",
                        }
                    },
                }
            },
        )
        return _response(
            200,
            {
                "messageId": response.get("MessageId", ""),
                "message": "Feedback sent.",
            },
        )
    except ValueError as exc:
        log.warning("validation_error", error=str(exc))
        return _response(400, {"error": {"code": "validation_error", "message": str(exc)}})
    except Exception as exc:  # noqa: BLE001
        log.error("feedback_error", error=str(exc), exc_info=True)
        return _response(502, {"error": {"code": "feedback_error", "message": "Feedback send failed"}})


def _response(status: int, body: dict[str, object]) -> dict[str, object]:
    return {
        "statusCode": status,
        "headers": {"Content-Type": "application/json", "Access-Control-Allow-Origin": "*"},
        "body": json.dumps(body),
    }
