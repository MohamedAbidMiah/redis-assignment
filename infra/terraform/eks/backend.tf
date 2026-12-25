terraform {
  backend "s3" {
    key          = "dev/eks/terraform.tfstate"
    region       = "eu-west-2"
    profile      = "admin"
    encrypt      = true
    use_lockfile = true
  }
}
