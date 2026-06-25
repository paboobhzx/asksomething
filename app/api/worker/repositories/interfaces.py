from __future__ import annotations

from abc import ABC, abstractmethod
from datetime import datetime

from ..domain.models import AnalyticsSummary, QueryHistoryItem


class WorkerHistoryRepository(ABC):
    @abstractmethod
    def list_since(self, since: datetime) -> list[QueryHistoryItem]:
        raise NotImplementedError

    @abstractmethod
    def save_summary(self, summary: AnalyticsSummary) -> None:
        raise NotImplementedError

