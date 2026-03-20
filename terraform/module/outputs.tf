output "cars_table_name" {
  description = "Name of the cars DynamoDB table"
  value       = aws_dynamodb_table.cars.name
}

output "interests_table_name" {
  description = "Name of the interests DynamoDB table"
  value       = aws_dynamodb_table.interests.name
}

output "iam_user_name" {
  description = "Name of the IAM user for the agent"
  value       = aws_iam_user.agent.name
}
