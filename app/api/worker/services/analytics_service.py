from __future__ import annotations

import json
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

from ..domain.models import AnalyticsSummary, QueryHistoryItem
from ..repositories.interfaces import WorkerHistoryRepository


@dataclass(slots=True)
class S3ArchiveWriter:
    client: object
    bucket_name: str

    def write(self, summary: AnalyticsSummary, records: list[QueryHistoryItem]) -> str:
        key = f"analytics/{summary.window_end:%Y/%m/%d/%H%M%S}.json"
        payload = {
            "summary": summary.to_dict(),
            "records": [
                {
                    "question": record.question,
                    "answer": record.answer,
                    "latency_ms": record.latency_ms,
                    "model_id": record.model_id,
                    "created_at": record.created_at.isoformat(),
                    "citations": record.citations,
                    "low_confidence": record.is_low_confidence,
                }
                for record in records
            ],
        }
        self.client.put_object(
            Bucket=self.bucket_name,
            Key=key,
            Body=json.dumps(payload).encode("utf-8"),
            ContentType="application/json",
        )
        return key


@dataclass(slots=True)
class AnalyticsService:
    history: WorkerHistoryRepository
    archive_writer: S3ArchiveWriter

    def run(self, window_minutes: int = 60) -> AnalyticsSummary:
        now = datetime.now(tz=timezone.utc)
        since = now - timedelta(minutes=window_minutes)
        records = self.history.list_since(since)
        summary = AnalyticsSummary(
            window_start=since,
            window_end=now,
            total_queries=len(records),
            low_confidence_queries=sum(1 for record in records if record.is_low_confidence),
            average_latency_ms=_average_latency(records),
        )
        self.history.save_summary(summary)
        self.archive_writer.write(summary, records)
        return summary


def _average_latency(records: list[QueryHistoryItem]) -> int:
    if not records:
        return 0
    return int(sum(record.latency_ms for record in records) / len(records))

