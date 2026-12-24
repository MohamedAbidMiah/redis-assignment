output "state_bucket_name" {
  description = "Name of the Terraform remote state bucket"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "aws_region" {
  description = "Region containing the Terraform state bucket"
  value       = var.aws_region
}

output "aws_account_id" {
  description = "AWS account used for infrastructure deployment"
  value       = data.aws_caller_identity.current.account_id
}
