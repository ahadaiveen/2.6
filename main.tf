resource "aws_dynamodb_table" "bookinventory" {
  name         = "ryan-bookinventory"
  billing_mode = "PAY_PER_REQUEST"

  hash_key  = "ISBN"
  range_key = "Genre"

  attribute {
    name = "ISBN"
    type = "S"
  }

  attribute {
    name = "Genre"
    type = "S"
  }
}

resource "aws_dynamodb_table_item" "book1" {
  table_name = aws_dynamodb_table.bookinventory.name
  hash_key   = aws_dynamodb_table.bookinventory.hash_key
  range_key  = aws_dynamodb_table.bookinventory.range_key

  item = jsonencode({
    ISBN   = { S = "978-0134685991" }
    Genre  = { S = "Technology" }
    Title  = { S = "Effective Java" }
    Author = { S = "Joshua Bloch" }
  })
}

resource "aws_dynamodb_table_item" "book2" {
  table_name = aws_dynamodb_table.bookinventory.name
  hash_key   = aws_dynamodb_table.bookinventory.hash_key
  range_key  = aws_dynamodb_table.bookinventory.range_key

  item = jsonencode({
    ISBN   = { S = "978-1491950357" }
    Genre  = { S = "Cloud" }
    Title  = { S = "Terraform Up and Running" }
    Author = { S = "Yevgeniy Brikman" }
  })
}

resource "aws_iam_policy" "dynamodb_read" {
  name = "ryan-dynamodb-read-v2"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:List*",
          "dynamodb:Describe*",
          "dynamodb:Get*",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:BatchGetItem"
        ]
        Resource = aws_dynamodb_table.bookinventory.arn
      },
      {
        Effect = "Allow"
        Action = [
          "dynamodb:ListTables"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role" "dynamodb_read_role" {
  name = "ryan-dynamodb-read-role-v2"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.dynamodb_read_role.name
  policy_arn = aws_iam_policy.dynamodb_read.arn
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ryan-dynamodb-read-instance-profile-v2"
  role = aws_iam_role.dynamodb_read_role.name
}