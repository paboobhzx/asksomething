from __future__ import annotations

import json
from dataclasses import dataclass
from typing import Any

from .interfaces import KnowledgeBaseAdapter, LLMAdapter
from ..domain.models import AskFilters, Citation


@dataclass(slots=True)
class BedrockAdapter(KnowledgeBaseAdapter, LLMAdapter):
    agent_runtime: object
    runtime: object
    knowledge_base_id: str
    model_id: str

    def retrieve(self, question: str, filters: AskFilters | None = None, top_k: int = 5) -> list[Citation]:
        vector_search: dict[str, Any] = {
            "numberOfResults": top_k,
        }
        retrieval_filter = _build_retrieval_filter(filters)
        if retrieval_filter:
            vector_search["filter"] = retrieval_filter

        response = self.agent_runtime.retrieve(
            knowledgeBaseId=self.knowledge_base_id,
            retrievalQuery={"text": question},
            retrievalConfiguration={
                "vectorSearchConfiguration": vector_search,
            },
        )

        min_score = filters.min_score if filters else None
        results = response.get("retrievalResults", [])
        citations: list[Citation] = []
        for item in results:
            content = item.get("content", {}).get("text", "")
            score = float(item.get("score", 0.0))
            if not content:
                continue
            if min_score is not None and score < min_score:
                continue
            citations.append(
                Citation(
                    document_id=item.get("location", {}).get("s3Location", {}).get("uri", "unknown"),
                    snippet=content,
                    score=score,
                    metadata=item.get("metadata", {}),
                )
            )
        return citations

    def generate(self, prompt: str) -> str:
        response = self.runtime.invoke_model(
            modelId=self.model_id,
            contentType="application/json",
            accept="application/json",
            body=json.dumps(
                {
                    "messages": [
                        {
                            "role": "user",
                            "content": [{"text": prompt}],
                        }
                    ],
                    "inferenceConfig": {
                        "max_new_tokens": 1000,
                        "temperature": 0.1,
                        "top_p": 0.9,
                    },
                }
            ),
        )
        payload = json.loads(response["body"].read())
        return payload["output"]["message"]["content"][0]["text"]


def _build_retrieval_filter(filters: AskFilters | None) -> dict[str, Any] | None:
    if filters is None:
        return None

    conditions: list[dict[str, Any]] = []

    if filters.tags:
        conditions.append({"in": {"key": "tags", "value": filters.tags}})

    if filters.date_from:
        conditions.append({"greaterThanOrEquals": {"key": "ingested_at", "value": filters.date_from}})

    if filters.date_to:
        conditions.append({"lessThanOrEquals": {"key": "ingested_at", "value": filters.date_to}})

    if not conditions:
        return None

    if len(conditions) == 1:
        return conditions[0]

    return {"andAll": conditions}
