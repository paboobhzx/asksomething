from __future__ import annotations

import logging

import structlog


def get_logger(name: str) -> structlog.stdlib.BoundLogger:
    logging.basicConfig(level=logging.INFO)
    structlog.configure(
        wrapper_class=structlog.make_filtering_bound_logger(logging.INFO),
        processors=[structlog.processors.JSONRenderer()],
    )
    return structlog.get_logger(name)


def with_request_id(logger: structlog.stdlib.BoundLogger, request_id: str) -> structlog.stdlib.BoundLogger:
    return logger.bind(request_id=request_id)

