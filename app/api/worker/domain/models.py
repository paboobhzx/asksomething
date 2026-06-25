from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime
from typing import Any


@dataclass(frozen=True, slots=True)
class QueryHistoryItem:
    question: str
    answer: str
    latency_ms: int
    model_id: str
    created_at: datetime
    citations: list[dict[str, Any]] = field(default_factory=list)

    @property
    def is_low_confidence(self) -> bool:
        if not self.citations:
            return True
        best_score = max(float(item.get("score", 0.0)) for item in self.citations)
        return best_score < 0.6


@dataclass(frozen=True, slots=True)
class AnalyticsSummary:
    window_start: datetime
    window_end: datetime
    total_queries: int
    low_confidence_queries: int
    average_latency_ms: int

    def to_dict(self) -> dict[str, Any]:
        return {
            "window_start": self.window_start.isoformat(),
            "window_end": self.window_end.isoformat(),
            "total_queries": self.total_queries,
            "low_confidence_queries": self.low_confidence_queries,
            "average_latency_ms": self.average_latency_ms,
        }

