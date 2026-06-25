from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


@dataclass(frozen=True, slots=True)
class AskFilters:
    tags: list[str] = field(default_factory=list)
    date_from: str | None = None
    date_to: str | None = None
    min_score: float | None = None


@dataclass(slots=True)
class Citation:
    document_id: str
    snippet: str
    score: float
    metadata: dict[str, Any] = field(default_factory=dict)


@dataclass(slots=True)
class Answer:
    answer: str
    citations: list[Citation]
    latency_ms: int
    model_id: str

    def to_dict(self) -> dict[str, Any]:
        return {
            "answer": self.answer,
            "citations": [
                {
                    "document_id": item.document_id,
                    "snippet": item.snippet,
                    "score": item.score,
                    "metadata": item.metadata,
                }
                for item in self.citations
            ],
            "latency_ms": self.latency_ms,
            "model_id": self.model_id,
        }


@dataclass(slots=True)
class QueryRecord:
    question: str
    answer: str
    citations: list[Citation]
    session_id: str | None
    latency_ms: int
    model_id: str
    filters: AskFilters | None = None
