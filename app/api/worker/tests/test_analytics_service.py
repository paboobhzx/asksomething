from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

from app.api.worker.domain.models import AnalyticsSummary, QueryHistoryItem
from app.api.worker.services.analytics_service import AnalyticsService


@dataclass
class _History:
    records: list[QueryHistoryItem]

    def list_since(self, since: datetime) -> list[QueryHistoryItem]:
        return [record for record in self.records if record.created_at >= since]

    def save_summary(self, summary: AnalyticsSummary) -> None:
        self.summary = summary


@dataclass
class _Archive:
    def write(self, summary: AnalyticsSummary, records: list[QueryHistoryItem]) -> str:
        self.summary = summary
        self.records = records
        return "analytics/summary.json"


def test_analytics_service_builds_summary_and_archives() -> None:
    now = datetime.now(tz=timezone.utc)
    history = _History(
        records=[
            QueryHistoryItem(
                question="Q1",
                answer="A1",
                latency_ms=100,
                model_id="amazon.nova-pro-v1:0",
                created_at=now - timedelta(minutes=10),
                citations=[{"score": 0.8}],
            ),
            QueryHistoryItem(
                question="Q2",
                answer="A2",
                latency_ms=200,
                model_id="amazon.nova-pro-v1:0",
                created_at=now - timedelta(minutes=5),
                citations=[{"score": 0.4}],
            ),
        ]
    )
    archive = _Archive()
    service = AnalyticsService(history=history, archive_writer=archive)  # type: ignore[arg-type]

    summary = service.run(window_minutes=60)

    assert summary.total_queries == 2
    assert summary.low_confidence_queries == 1
    assert summary.average_latency_ms == 150
    assert archive.records[0].question == "Q1"

