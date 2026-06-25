from __future__ import annotations

from abc import ABC, abstractmethod

from ..domain.models import QueryRecord


class QueryHistoryRepository(ABC):
    @abstractmethod
    def save(self, record: QueryRecord) -> None:
        raise NotImplementedError

