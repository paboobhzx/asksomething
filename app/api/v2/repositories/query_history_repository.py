from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from uuid import uuid4

from .interfaces import QueryHistoryRepository
from ..domain.models import QueryRecord
from shared.dynamodb import to_dynamodb_value


@dataclass(slots=True)
class DynamoDBQueryHistoryRepository(QueryHistoryRepository):
    table: object

    def save(self, record: QueryRecord) -> None:
        now = datetime.now(tz=timezone.utc)
        ttl = int(now.timestamp()) + 60 * 60 * 24 * 90
        item = {
            "pk": f"QUERY#{uuid4()}",
            "sk": "META",
            "created_at": now.isoformat(),
            "user_session_id": record.session_id or "anonymous",
            "question": record.question,
            "answer": record.answer,
            "filters": _serialize_filters(record),
            "citations": [
                {
                    "document_id": citation.document_id,
                    "score": citation.score,
                    "snippet": citation.snippet,
                    "metadata": citation.metadata,
                }
                for citation in record.citations
            ],
            "latency_ms": record.latency_ms,
            "model_id": record.model_id,
            "ttl": ttl,
        }
        self.table.put_item(Item=to_dynamodb_value(item))


def _serialize_filters(record: QueryRecord) -> dict[str, object]:
    if record.filters is None:
        return {}
    return {
        "tags": record.filters.tags,
        "date_from": record.filters.date_from,
        "date_to": record.filters.date_to,
        "min_score": record.filters.min_score,
    }
