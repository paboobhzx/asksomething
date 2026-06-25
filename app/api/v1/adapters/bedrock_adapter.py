from __future__ import annotations

import json
from dataclasses import dataclass

from .interfaces import KnowledgeBaseAdapter, LLMAdapter
from ..domain.models import Citation


@dataclass(slots=True)
class BedrockAdapter(KnowledgeBaseAdapter, LLMAdapter):
    agent_runtime: object
    runtime: object
    knowledge_base_id: str
    model_id: str

    def retrieve(self, question: str, top_k: int = 5) -> list[Citation]:
        response = self.agent_runtime.retrieve(
            knowledgeBaseId=self.knowledge_base_id,
            retrievalQuery={"text": question},
            retrievalConfiguration={
                "vectorSearchConfiguration": {
                    "numberOfResults": top_k,
                }
            },
        )
        results = response.get("retrievalResults", [])
        citations: list[Citation] = []
        for item in results:
            content = item.get("content", {}).get("text", "")
            if not content:
                continue
            citations.append(
                Citation(
                    document_id=item.get("location", {}).get("s3Location", {}).get("uri", "unknown"),
                    snippet=content,
                    score=float(item.get("score", 0.0)),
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

