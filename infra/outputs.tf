output "ledger_table" {
  value = aws_dynamodb_table.ledger.name
}

output "balances_table" {
  value = aws_dynamodb_table.balances.name
}

output "lambda_function_name" {
  value = aws_lambda_function.worker.function_name
}
