from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Any

from boto3.dynamodb.conditions import Attr

from ..domain.models import AnalyticsSummary, QueryHistoryItem
from .interfaces import WorkerHistoryRepository


@dataclass(slots=True)
class DynamoDBWorkerHistoryRepository(WorkerHistoryRepository):
    table: object

    def list_since(self, since: datetime) -> list[QueryHistoryItem]:
        response = self.table.scan(FilterExpression=Attr("created_at").gte(since.isoformat()))
        items = response.get("Items", [])
        return [_to_item(item) for item in items if _is_query_item(item)]

    def save_summary(self, summary: AnalyticsSummary) -> None:
        now = datetime.now(tz=timezone.utc)
        self.table.put_item(
            Item={
                "pk": f"SUMMARY#{summary.window_end.isoformat()}",
                "sk": "META",
                "created_at": now.isoformat(),
                "window_start": summary.window_start.isoformat(),
                "window_end": summary.window_end.isoformat(),
                "total_queries": summary.total_queries,
                "low_confidence_queries": summary.low_confidence_queries,
                "average_latency_ms": summary.average_latency_ms,
                "type": "analytics_summary",
            }
        )


def _is_query_item(item: dict[str, Any]) -> bool:
    return item.get("sk") == "META" and str(item.get("pk", "")).startswith("QUERY#")


def _to_item(item: dict[str, Any]) -> QueryHistoryItem:
    return QueryHistoryItem(
        question=str(item.get("question", "")),
        answer=str(item.get("answer", "")),
        latency_ms=int(item.get("latency_ms", 0)),
        model_id=str(item.get("model_id", "")),
        created_at=_parse_dt(str(item.get("created_at", ""))),
        citations=_normalize_citations(item.get("citations")),
    )


def _normalize_citations(raw: object) -> list[dict[str, Any]]:
    if not isinstance(raw, list):
        return []

    citations: list[dict[str, Any]] = []
    for item in raw:
        if isinstance(item, dict):
            citations.append(dict(item))
    return citations


def _parse_dt(raw: str) -> datetime:
    parsed = datetime.fromisoformat(raw)
    if parsed.tzinfo is None:
        return parsed.replace(tzinfo=timezone.utc)
    return parsed

