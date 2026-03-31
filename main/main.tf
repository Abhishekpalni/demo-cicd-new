provider "aws"{
    region = "ap-south-1"
}
resource "aws_iam_role" "lambda_role" {
  name = "lambda_execution_role"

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

resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Archive a single file.

data "archive_file" "init" {
  type        = "zip"
  source_file = "${path.module}./lambda_python/hello-python.py"
  output_path = "${path.module}./lambda_python/hello-python.zip"
}

resource "aws_lambda_function" "example" {
  filename      = "${path.module}./lambda_python/hello-python.zip"
  function_name = "abhi-2026-demo"
  role          = aws_iam_role.lambda_role.arn
  handler       = "hello-python/lambda_handler"
  source_code_hash=filebase64sha256("${path.module}./lambda_python/hello-python.zip")
  

  runtime = "python3.11"
 
}