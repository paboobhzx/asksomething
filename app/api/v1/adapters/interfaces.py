from __future__ import annotations

from abc import ABC, abstractmethod

from ..domain.models import Citation


class KnowledgeBaseAdapter(ABC):
    @abstractmethod
    def retrieve(self, question: str, top_k: int = 5) -> list[Citation]:
        raise NotImplementedError


class LLMAdapter(ABC):
    @abstractmethod
    def generate(self, prompt: str) -> str:
        raise NotImplementedError

