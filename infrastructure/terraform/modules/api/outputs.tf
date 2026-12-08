output "api_endpoint" {
  value = aws_apigatewayv2_api.this.api_endpoint
}

output "lambda_name" {
  value = aws_lambda_function.incident_api.function_name
}
