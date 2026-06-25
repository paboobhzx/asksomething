from __future__ import annotations

from dataclasses import dataclass
from time import monotonic
from typing import Any

from ..adapters.interfaces import KnowledgeBaseAdapter, LLMAdapter
from ..domain.models import Answer, AskFilters, Citation, QueryRecord
from ..repositories.interfaces import QueryHistoryRepository


@dataclass(slots=True)
class AskService:
    kb: KnowledgeBaseAdapter
    llm: LLMAdapter
    history: QueryHistoryRepository
    model_id: str

    def ask(
        self,
        question: str,
        session_id: str | None = None,
        filters: AskFilters | None = None,
        attachments: list[dict[str, Any]] | None = None,
    ) -> Answer:
        started = monotonic()
        citations = self.kb.retrieve(question, filters=filters)
        prompt = self._build_prompt(question, citations, attachments=attachments)
        answer_text = self.llm.generate(prompt)
        latency_ms = int((monotonic() - started) * 1000)
        self.history.save(
            QueryRecord(
                question=question,
                answer=answer_text,
                citations=citations,
                session_id=session_id,
                latency_ms=latency_ms,
                model_id=self.model_id,
                filters=filters,
            )
        )
        return Answer(answer=answer_text, citations=citations, latency_ms=latency_ms, model_id=self.model_id)

    def _build_prompt(
        self,
        question: str,
        citations: list[Citation],
        attachments: list[dict[str, Any]] | None = None,
    ) -> str:
        context = "\n\n".join(
            f"Source: {citation.document_id}\nScore: {citation.score}\nContext: {citation.snippet}"
            for citation in citations
        )
        attachment_context = _format_attachments(attachments)
        return (
            "Answer the question using only the provided context. "
            "If the context is insufficient, say so explicitly.\n\n"
            f"Context:\n{context}{attachment_context}\n\nQuestion: {question}\n\nAnswer:"
        )


def _format_attachments(attachments: list[dict[str, Any]] | None) -> str:
    if not attachments:
        return ""

    rendered: list[str] = []
    for attachment in attachments:
        name = str(attachment.get("name") or "attachment")
        language = str(attachment.get("detectedLanguage") or "unknown")
        preview = str(attachment.get("preview") or "").strip()
        if not preview:
            continue
        rendered.append(f"Attachment: {name}\nLanguage: {language}\nPreview:\n{preview}")

    if not rendered:
        return ""

    return "\n\nUploaded documents:\n" + "\n\n".join(rendered)
