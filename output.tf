output "table_name" {
  value = aws_dynamodb_table.bookinventory.name
}

output "table_arn" {
  value = aws_dynamodb_table.bookinventory.arn
}

output "ec2_public_ip" {
  value = aws_instance.dynamodb_ec2.public_ip
}