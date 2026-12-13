output "dynamodb_table_name" {
  description = "DynamoDB table name for cart service"
  value       = aws_dynamodb_table.carts.name
}

output "dynamodb_table_arn" {
  description = "DynamoDB table ARN (used later for Cart IRSA role)"
  value       = aws_dynamodb_table.carts.arn
}

output "lambda_function_name" {
  description = "Cart analytics Lambda function name"
  value       = aws_lambda_function.cart_analytics.function_name
}