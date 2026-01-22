terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.primary #"us-east-1"
  alias  = "primary"
}
provider "aws" {
  region = var.secondary #"us-west-1"
  alias  = "secondary"

}
