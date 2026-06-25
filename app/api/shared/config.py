from __future__ import annotations

from dataclasses import dataclass
import os


@dataclass(frozen=True, slots=True)
class AskConfig:
    region: str
    knowledge_base_id: str
    query_history_table: str
    model_id: str


@dataclass(frozen=True, slots=True)
class UploadConfig:
    region: str
    upload_bucket_name: str


@dataclass(frozen=True, slots=True)
class FeedbackConfig:
    region: str
    feedback_recipient_email: str
    feedback_sender_email: str


@dataclass(frozen=True, slots=True)
class WorkerConfig:
    region: str
    query_history_table: str
    archive_bucket_name: str
    window_minutes: int


def load_config() -> AskConfig:
    return AskConfig(
        region=os.environ.get("AWS_REGION", "us-east-1"),
        knowledge_base_id=os.environ["KNOWLEDGE_BASE_ID"],
        query_history_table=os.environ["QUERY_HISTORY_TABLE"],
        model_id=os.environ.get("MODEL_ID", "amazon.nova-pro-v1:0"),
    )


def load_upload_config() -> UploadConfig:
    return UploadConfig(
        region=os.environ.get("AWS_REGION", "us-east-1"),
        upload_bucket_name=os.environ["UPLOAD_BUCKET_NAME"],
    )


def load_feedback_config() -> FeedbackConfig:
    return FeedbackConfig(
        region=os.environ.get("AWS_REGION", "us-east-1"),
        feedback_recipient_email=os.environ["FEEDBACK_RECIPIENT_EMAIL"],
        feedback_sender_email=os.environ.get("FEEDBACK_SENDER_EMAIL", "no-reply@pablobhz.cloud"),
    )


def load_worker_config() -> WorkerConfig:
    return WorkerConfig(
        region=os.environ.get("AWS_REGION", "us-east-1"),
        query_history_table=os.environ["QUERY_HISTORY_TABLE"],
        archive_bucket_name=os.environ["ARCHIVE_BUCKET_NAME"],
        window_minutes=int(os.environ.get("WORKER_WINDOW_MINUTES", "60")),
    )
