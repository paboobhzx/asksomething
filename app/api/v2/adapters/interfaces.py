from __future__ import annotations

from abc import ABC, abstractmethod

from ..domain.models import AskFilters, Citation


class KnowledgeBaseAdapter(ABC):
    @abstractmethod
    def retrieve(self, question: str, filters: AskFilters | None = None, top_k: int = 5) -> list[Citation]:
        raise NotImplementedError


class LLMAdapter(ABC):
    @abstractmethod
    def generate(self, prompt: str) -> str:
        raise NotImplementedError
