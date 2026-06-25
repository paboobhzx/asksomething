from __future__ import annotations

import json

import boto3

from shared.config import load_worker_config
from shared.logging import get_logger
from .repositories.query_history_repository import DynamoDBWorkerHistoryRepository
from .services.analytics_service import AnalyticsService, S3ArchiveWriter

config = load_worker_config()
logger = get_logger(__name__)

_ddb = boto3.resource("dynamodb", region_name=config.region)
_s3 = boto3.client("s3", region_name=config.region)

_history = DynamoDBWorkerHistoryRepository(table=_ddb.Table(config.query_history_table))
_archive_writer = S3ArchiveWriter(client=_s3, bucket_name=config.archive_bucket_name)
_service = AnalyticsService(history=_history, archive_writer=_archive_writer)


def lambda_handler(event: dict[str, object], _context: object) -> dict[str, object]:
    logger.info("worker_invoked", event_type=str(event.get("detail-type") or event.get("source") or "scheduled"))
    summary = _service.run(window_minutes=config.window_minutes)
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(summary.to_dict()),
    }
