
# ─────────────────────────────────────────────────────────────────────────────
# Remote backend — state stored in S3, locking via DynamoDB
# (Provisioned by the bootstrap/ folder)
# ─────────────────────────────────────────────────────────────────────────────
terraform {
  backend "s3" {
    bucket         = "tfstate-etl-spark-lpeyjcnd"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "tflock-etl-spark-lpeyjcnd"
    encrypt        = true
  }
}

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.4"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "random_string" "suffix" {
  length  = 18
  special = false
  upper   = false
}

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "scripts" {
  bucket        = "${var.scripts_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true

  tags = {
    Name        = "${var.scripts_bucket_base_name}-${random_string.suffix.result}"
    Environment = var.environment
    Purpose     = "glue-scripts"
  }
}

resource "aws_s3_bucket" "data" {
  bucket        = "${var.data_bucket_base_name}-${random_string.suffix.result}"
  force_destroy = true

  tags = {
    Name        = "${var.data_bucket_base_name}-${random_string.suffix.result}"
    Environment = var.environment
    Purpose     = "landing-temp-output"
  }
}

resource "aws_s3_bucket_versioning" "scripts" {
  bucket = aws_s3_bucket.scripts.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "data" {
  bucket = aws_s3_bucket.data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "scripts" {
  bucket = aws_s3_bucket.scripts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "glue_test_script" {
  bucket       = aws_s3_bucket.scripts.id
  key          = "scripts/${var.glue_script_key}"
  content      = <<-EOT
print("Hello from TEST script")
EOT
  content_type = "text/x-python"
}

resource "aws_iam_role" "glue_job" {
  name = "${var.glue_role_base_name}-${random_string.suffix.result}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Principal = {
          Service = "glue.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "glue_job" {
  name = "${var.glue_role_policy_base_name}-${random_string.suffix.result}"
  role = aws_iam_role.glue_job.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.scripts.arn,
          "${aws_s3_bucket.scripts.arn}/*",
          aws_s3_bucket.data.arn,
          "${aws_s3_bucket.data.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_glue_job" "etl" {
  name              = "${var.glue_job_base_name}-${random_string.suffix.result}"
  role_arn          = aws_iam_role.glue_job.arn
  glue_version      = var.glue_version
  number_of_workers = var.number_of_workers
  worker_type       = var.worker_type
  timeout           = var.timeout_minutes
  max_retries       = var.max_retries
  execution_class   = var.execution_class

  command {
    name            = "glueetl"
    python_version  = "3"
    script_location = "s3://${aws_s3_bucket.scripts.bucket}/scripts/${var.glue_script_key}"
  }

  default_arguments = {
    "--job-language"                     = "python"
    "--TempDir"                          = "s3://${aws_s3_bucket.data.bucket}/${var.temp_prefix}/"
    "--enable-continuous-cloudwatch-log" = "true"
    "--enable-metrics"                   = ""
    "--enable-auto-scaling"              = "true"
    "--source_landing_path"              = "s3://${aws_s3_bucket.data.bucket}/${var.landing_prefix}/"
    "--target_output_path"               = "s3://${aws_s3_bucket.data.bucket}/${var.output_prefix}/"
  }

  depends_on = [
    aws_s3_bucket.scripts,
    aws_s3_bucket.data,
    aws_s3_object.glue_test_script
  ]
}
