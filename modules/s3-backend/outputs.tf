output "bucket_url" {
  description = "URL of the Terraform state S3 bucket"
  value       = "s3://${aws_s3_bucket.terraform_state.bucket}"
}

output "bucket_name" {
  description = "Name of the Terraform state S3 bucket"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB state locking table"
  value       = aws_dynamodb_table.terraform_locks.name
}
