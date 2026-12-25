data "terraform_remote_state" "network" {
  backend = "s3"

  config = {
    bucket  = var.state_bucket_name
    key     = "dev/network/terraform.tfstate"
    region  = var.aws_region
    profile = "admin"
  }
}

locals {
  cluster_name = "${var.project_name}-${var.environment}-eks"

  vpc_id = data.terraform_remote_state.network.outputs.vpc_id

  private_subnet_ids = (
    data.terraform_remote_state.network.outputs.private_subnet_ids
  )

  public_subnet_ids = (
    data.terraform_remote_state.network.outputs.public_subnet_ids
  )
}