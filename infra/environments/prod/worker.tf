resource "aws_s3_bucket" "worker_archive" {
  bucket = "${local.name_prefix}-s3-worker-archive-${data.aws_caller_identity.current.account_id}"
}

resource "aws_s3_bucket_public_access_block" "worker_archive" {
  bucket = aws_s3_bucket.worker_archive.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "worker_archive" {
  bucket = aws_s3_bucket.worker_archive.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "worker_archive" {
  bucket = aws_s3_bucket.worker_archive.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "worker_archive" {
  bucket = aws_s3_bucket.worker_archive.id

  rule {
    id     = "expire-old-analytics"
    status = "Enabled"

    filter {}

    expiration {
      days = 90
    }
  }
}

module "worker" {
  source        = "../../modules/lambda-private"
  function_name = "${local.name_prefix}-lambda-worker"
  handler       = "worker.handler.lambda_handler"
  source_dir    = abspath("${path.root}/../../../app/api")
  environment_variables = {
    QUERY_HISTORY_TABLE   = module.query_history.name
    ARCHIVE_BUCKET_NAME   = aws_s3_bucket.worker_archive.bucket
    WORKER_WINDOW_MINUTES = "60"
  }
  subnet_ids         = [module.networking.private_subnet_id]
  security_group_ids = [module.networking.lambda_sg_id]
  inline_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "dynamodb:Scan",
        "dynamodb:PutItem",
      ]
      Resource = [module.query_history.arn]
    },
    {
      Effect = "Allow"
      Action = [
        "s3:PutObject",
      ]
      Resource = ["${aws_s3_bucket.worker_archive.arn}/*"]
    },
  ]
}

resource "aws_cloudwatch_event_rule" "worker" {
  name                = "${local.name_prefix}-event-worker-hourly"
  description         = "Run the private worker hourly."
  schedule_expression = "rate(1 hour)"
}

resource "aws_cloudwatch_event_target" "worker" {
  rule      = aws_cloudwatch_event_rule.worker.name
  target_id = "worker"
  arn       = module.worker.function_arn
}

resource "aws_lambda_permission" "worker_eventbridge" {
  statement_id  = "AllowExecutionFromEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = module.worker.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.worker.arn
}

