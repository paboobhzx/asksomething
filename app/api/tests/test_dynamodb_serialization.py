from __future__ import annotations

from decimal import Decimal

from app.api.shared.dynamodb import to_dynamodb_value


def test_to_dynamodb_value_converts_nested_floats_to_decimal() -> None:
    item = to_dynamodb_value(
        {
            "score": 0.91,
            "citations": [{"metadata": {"confidence": 0.7}}],
        }
    )

    assert item["score"] == Decimal("0.91")
    assert item["citations"][0]["metadata"]["confidence"] == Decimal("0.7")
