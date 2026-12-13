resource "aws_dynamodb_table" "carts" {
  name             = "${var.project_name}-${var.environment}-carts"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "id"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "customerId"
    type = "S"
  }

  global_secondary_index {
    name            = "idx_global_customerId"
    hash_key        = "customerId"
    projection_type = "ALL"
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-carts"
    Environment = var.environment
  }
}

data "archive_file" "cart_analytics" {
  type        = "zip"
  source_file = "${path.module}/lambda/handler.py"
  output_path = "${path.module}/lambda/cart_analytics.zip"
}

resource "aws_iam_role" "lambda_exec" {
  name = "${var.project_name}-${var.environment}-cart-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_dynamodb_stream" {
  name = "${var.project_name}-${var.environment}-dynamodb-stream-policy"
  role = aws_iam_role.lambda_exec.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetRecords",
          "dynamodb:GetShardIterator",
          "dynamodb:DescribeStream",
          "dynamodb:ListStreams"
        ]
        Resource = aws_dynamodb_table.carts.stream_arn
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "cart_analytics" {
  name              = "/aws/lambda/${var.project_name}-${var.environment}-cart-analytics"
  retention_in_days = 7
}

resource "aws_lambda_function" "cart_analytics" {
  function_name    = "${var.project_name}-${var.environment}-cart-analytics"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.cart_analytics.output_path
  source_code_hash = data.archive_file.cart_analytics.output_base64sha256
  timeout          = 15
  memory_size      = 128

  depends_on = [
    aws_cloudwatch_log_group.cart_analytics,
    aws_iam_role_policy_attachment.lambda_basic
  ]
}

resource "aws_lambda_event_source_mapping" "cart_stream" {
  event_source_arn  = aws_dynamodb_table.carts.stream_arn
  function_name     = aws_lambda_function.cart_analytics.arn
  starting_position = "LATEST"
  batch_size        = 10
}