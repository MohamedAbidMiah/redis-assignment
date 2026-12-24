variable "aws_region" {
  description = "AWS region for Terraform state storage"
  type        = string
  default     = "eu-west-2"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "redis-fastapi"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}
