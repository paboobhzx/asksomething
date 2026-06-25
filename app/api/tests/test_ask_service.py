from __future__ import annotations

from app.api.v1.domain.models import Citation
from app.api.v1.services.ask_service import AskService


class _KB:
    def retrieve(self, question: str, top_k: int = 5) -> list[Citation]:
        return [Citation(document_id="doc-1", snippet=f"context for {question}", score=0.9)]


class _LLM:
    def generate(self, prompt: str) -> str:
        self.prompt = prompt
        return f"answer: {prompt[:20]}"


class _History:
    def save(self, record) -> None:  # type: ignore[no-untyped-def]
        self.record = record


def test_ask_service_returns_answer() -> None:
    service = AskService(kb=_KB(), llm=_LLM(), history=_History(), model_id="amazon.nova-pro-v1:0")
    result = service.ask("What is Kuiper?")
    assert result.answer.startswith("answer:")
    assert result.citations[0].document_id == "doc-1"


def test_ask_service_includes_attachment_language_in_prompt() -> None:
    llm = _LLM()
    service = AskService(kb=_KB(), llm=llm, history=_History(), model_id="amazon.nova-pro-v1:0")

    service.ask(
        "What does the document say?",
        attachments=[
            {
                "name": "brief.pdf",
                "detectedLanguage": "pt",
                "preview": "Este documento descreve a arquitetura.",
            }
        ],
    )

    assert "Language: pt" in llm.prompt
