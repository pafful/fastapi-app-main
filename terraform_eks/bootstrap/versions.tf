terraform {
  required_version = ">= 1.10.0"
  
  backend "s3" {
    bucket       = "fastapi-eks-tfstate-584545442808-us-east-1"
    key          = "fastapi-eks/bootstrap/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
 
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
