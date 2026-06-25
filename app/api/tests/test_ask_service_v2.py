from __future__ import annotations

from app.api.v2.domain.models import AskFilters, Citation
from app.api.v2.services.ask_service import AskService


class _KB:
    def __init__(self) -> None:
        self.filters: AskFilters | None = None

    def retrieve(self, question: str, filters: AskFilters | None = None, top_k: int = 5) -> list[Citation]:
        self.filters = filters
        return [
            Citation(
                document_id="doc-2",
                snippet=f"context for {question}",
                score=0.91,
                metadata={"title": "Doc 2", "tags": ["architecture"]},
            )
        ]


class _LLM:
    def generate(self, prompt: str) -> str:
        self.prompt = prompt
        return f"answer: {prompt[:20]}"


class _History:
    def save(self, record) -> None:  # type: ignore[no-untyped-def]
        self.record = record


def test_ask_service_v2_passes_filters_to_retrieval() -> None:
    kb = _KB()
    history = _History()
    service = AskService(kb=kb, llm=_LLM(), history=history, model_id="amazon.nova-pro-v1:0")
    filters = AskFilters(tags=["architecture"], min_score=0.7)

    result = service.ask("What is Kuiper?", filters=filters)

    assert result.answer.startswith("answer:")
    assert result.citations[0].metadata["title"] == "Doc 2"
    assert kb.filters == filters
    assert history.record.filters == filters
