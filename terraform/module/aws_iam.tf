data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_iam_user" "agent" {
  name = "${var.project_name}-agent-${var.environment}"
}

resource "aws_iam_policy" "agent" {
  name = "${var.project_name}-agent-policy-${var.environment}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "BedrockInvoke"
        Effect = "Allow"
        Action = [
          "bedrock:InvokeModel",
          "bedrock:InvokeModelWithResponseStream",
          "bedrock:InvokeModelWithBidirectionalStream"
        ]
        Resource = "arn:aws:bedrock:${data.aws_region.current.name}::foundation-model/amazon.nova-sonic-v1:0"
      },
      {
        Sid    = "DynamoDBReadCars"
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:Query",
          "dynamodb:Scan"
        ]
        Resource = [
          aws_dynamodb_table.cars.arn,
          "${aws_dynamodb_table.cars.arn}/index/*"
        ]
      },
      {
        Sid    = "DynamoDBWriteInterests"
        Effect = "Allow"
        Action = [
          "dynamodb:PutItem"
        ]
        Resource = aws_dynamodb_table.interests.arn
      }
    ]
  })
}

resource "aws_iam_user_policy_attachment" "agent" {
  user       = aws_iam_user.agent.name
  policy_arn = aws_iam_policy.agent.arn
}
