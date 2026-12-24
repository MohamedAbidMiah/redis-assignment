data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  name = "${var.project_name}-${var.environment}"

  availability_zones = slice(
    sort(data.aws_availability_zones.available.names),
    0,
    2
  )
}

module "vpc" {
  source = "./vpc"

  name                 = local.name
  vpc_cidr             = var.vpc_cidr
  availability_zones   = local.availability_zones
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  enable_nat_gateway   = var.enable_nat_gateway
}