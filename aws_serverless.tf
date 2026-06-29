# S3 Storage
resource "aws_s3_bucket" "terraform_state_bucket" {
  bucket = "mock-local-storage-bucket"
}

resource "aws_s3_bucket_versioning" "bucket_versioning" {
  bucket = aws_s3_bucket.terraform_state_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "bucket_encryption" {
  bucket = aws_s3_bucket.terraform_state_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# IAM Execution Role for Lambda
resource "aws_iam_role" "lambda_exec_role" {
  name = "serverless_lambda_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# Serverless Compute
resource "aws_lambda_function" "hello_world_api" {
  filename         = "lambda_payload.zip"
  function_name    = "hello_world_function"
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "bootstrap"
  runtime          = "provided.al2023" # Amazon Linux 2023 for statically linked Go binaries
  source_code_hash = filebase64sha256("lambda_payload.zip")
}

# DynamoDB Emulator Storage
resource "aws_dynamodb_table" "generic_data_table" {
  name           = "app_data"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

output "lambda_function_name" {
  value = aws_lambda_function.hello_world_api.function_name
}
