terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.2.0"
    }
  }
  required_version = ">= 1.0"

  # Comment out after first apply to migrate state to S3
  backend "local" {
    path = "terraform.tfstate"
  }
  
  # Uncomment after first apply to migrate state to S3
  # Replace bucket and dynamodb_table names with yours
  # backend "s3" {
  #  bucket         = "learn-deployment-infra-terraform-state-o4dyqr1e"
  #  key            = "setup/terraform.tfstate"
  #  region         = "us-east-1"
  #  dynamodb_table = "learn-deployment-infra-terraform-locks-o4dyqr1e"
  #  encrypt        = true
  # }
}

provider "aws" {
  region = "us-east-1"  # Change this to your preferred AWS region
} 