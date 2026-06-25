module "query_history" {
  source   = "../../modules/dynamodb-table"
  name     = "${local.name_prefix}-ddb-query-history"
  hash_key = "pk"
}

module "ask_v1" {
  source        = "../../modules/lambda-public"
  function_name = "${local.name_prefix}-lambda-ask-v1"
  handler       = "v1.handler.lambda_handler"
  source_dir    = abspath("${path.root}/../../../app/api")
  environment_variables = {
    KNOWLEDGE_BASE_ID   = module.kuiper.knowledge_base_id
    QUERY_HISTORY_TABLE = module.query_history.name
    UPLOAD_BUCKET_NAME  = module.kuiper.documents_bucket_name
    MODEL_ID            = "amazon.nova-pro-v1:0"
  }
  inline_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "bedrock:Retrieve",
        "bedrock:InvokeModel",
      ]
      Resource = [
        "arn:aws:bedrock:${var.aws_region}::foundation-model/amazon.nova-pro-v1:0",
        "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:knowledge-base/${module.kuiper.knowledge_base_id}",
      ]
    },
    {
      Effect = "Allow"
      Action = [
        "dynamodb:PutItem",
      ]
      Resource = [module.query_history.arn]
    },
    {
      Effect = "Allow"
      Action = [
        "s3:DeleteObject",
      ]
      Resource = ["${module.kuiper.documents_bucket_arn}/uploads/*"]
    },
  ]
}

module "ask_v2" {
  source        = "../../modules/lambda-public"
  function_name = "${local.name_prefix}-lambda-ask-v2"
  handler       = "v2.handler.lambda_handler"
  source_dir    = abspath("${path.root}/../../../app/api")
  environment_variables = {
    KNOWLEDGE_BASE_ID   = module.kuiper.knowledge_base_id
    QUERY_HISTORY_TABLE = module.query_history.name
    UPLOAD_BUCKET_NAME  = module.kuiper.documents_bucket_name
    MODEL_ID            = "amazon.nova-pro-v1:0"
  }
  inline_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "bedrock:Retrieve",
        "bedrock:InvokeModel",
      ]
      Resource = [
        "arn:aws:bedrock:${var.aws_region}::foundation-model/amazon.nova-pro-v1:0",
        "arn:aws:bedrock:${var.aws_region}:${data.aws_caller_identity.current.account_id}:knowledge-base/${module.kuiper.knowledge_base_id}",
      ]
    },
    {
      Effect = "Allow"
      Action = [
        "dynamodb:PutItem",
      ]
      Resource = [module.query_history.arn]
    },
    {
      Effect = "Allow"
      Action = [
        "s3:DeleteObject",
      ]
      Resource = ["${module.kuiper.documents_bucket_arn}/uploads/*"]
    },
  ]
  enable_alias_canary = true
  stable_version      = var.ask_v2_stable_version
  canary_weight       = 0.1
}

module "upload_document" {
  source        = "../../modules/lambda-public"
  function_name = "${local.name_prefix}-lambda-upload-document"
  handler       = "v1.upload_handler.lambda_handler"
  source_dir    = abspath("${path.root}/../../../app/api")
  environment_variables = {
    UPLOAD_BUCKET_NAME = module.kuiper.documents_bucket_name
  }
  inline_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "s3:PutObject",
      ]
      Resource = ["${module.kuiper.documents_bucket_arn}/*"]
    },
  ]
}

resource "aws_s3_bucket_lifecycle_configuration" "temporary_uploads" {
  bucket = module.kuiper.documents_bucket_name

  rule {
    id     = "expire-asksomething-temporary-uploads"
    status = "Enabled"

    filter {
      prefix = "uploads/"
    }

    expiration {
      days = 1
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

module "feedback" {
  source        = "../../modules/lambda-public"
  function_name = "${local.name_prefix}-lambda-feedback"
  handler       = "v1.feedback_handler.lambda_handler"
  source_dir    = abspath("${path.root}/../../../app/api")
  environment_variables = {
    FEEDBACK_RECIPIENT_EMAIL = var.alert_email
    FEEDBACK_SENDER_EMAIL    = "no-reply@pablobhz.cloud"
  }
  inline_policy_statements = [
    {
      Effect = "Allow"
      Action = [
        "ses:SendEmail",
      ]
      Resource = ["arn:aws:ses:${var.aws_region}:${data.aws_caller_identity.current.account_id}:identity/pablobhz.cloud"]
    },
  ]
}

module "api" {
  source = "../../modules/api-gateway-http"
  name   = "${local.name_prefix}-api"
  cors_allowed_origins = [
    "https://asksomething.pablobhz.cloud",
    "http://localhost:5173",
    "http://127.0.0.1:5173",
  ]
  throttling_burst_limit = 1000
  throttling_rate_limit  = 500
  routes = {
    "POST /v1/ask" = {
      lambda_invoke_arn    = module.ask_v1.invoke_arn
      lambda_function_name = module.ask_v1.function_name
    }
    "POST /v2/ask" = {
      lambda_invoke_arn    = module.ask_v2.live_alias_invoke_arn
      lambda_function_name = module.ask_v2.function_name
      lambda_qualifier     = "live"
    }
    "POST /upload" = {
      lambda_invoke_arn    = module.upload_document.invoke_arn
      lambda_function_name = module.upload_document.function_name
    }
    "POST /feedback" = {
      lambda_invoke_arn    = module.feedback.invoke_arn
      lambda_function_name = module.feedback.function_name
    }
  }
}

data "aws_caller_identity" "current" {}
