terraform {
  backend "s3" {
    bucket = "eks-ecommerce"
    key    = "terraform.tfstate"
    region = "us-east-1"
    encrypt = true
    use_lockfile = true
  }
}