variable "project_name" {
  description = "The name of the project for tagging resources"
  type        = string
}

resource "aws_servicecatalogappregistry_application" "project" {
  name        = var.project_name
  description = "AppRegistry application for project ${var.project_name}"
}

# S3 bucket for Terraform remote state storage
resource "aws_s3_bucket" "terraform_state" {
  bucket = "${var.project_name}-terraform-state-${random_string.bucket_suffix.result}"

  tags = merge(
    aws_servicecatalogappregistry_application.project.application_tag,
    {
      Project = var.project_name
    }
  )
}

# Random string for unique bucket name
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}

# Enable versioning
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Enable server-side encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Bucket policy to restrict access
resource "aws_s3_bucket_policy" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "DenyUnencryptedObjectUploads"
        Effect = "Deny"
        Principal = {
          AWS = "*"
        }
        Action = [
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.terraform_state.arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "AES256"
          }
        }
      },
      {
        Sid    = "DenyIncorrectEncryptionHeader"
        Effect = "Deny"
        Principal = {
          AWS = "*"
        }
        Action = [
          "s3:PutObject"
        ]
        Resource = "${aws_s3_bucket.terraform_state.arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "AES256"
          }
        }
      }
    ]
  })
}

# DynamoDB table for Terraform state locking
resource "aws_dynamodb_table" "terraform_locks" {
  name           = "${var.project_name}-terraform-locks-${random_string.bucket_suffix.result}"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = merge(
    aws_servicecatalogappregistry_application.project.application_tag,
    {
      Project = var.project_name
    }
  )
}

output "application_tag" {
  description = "The application tag to use for associating resources with this application"
  value       = aws_servicecatalogappregistry_application.project.application_tag
}

output "project_name" {
  description = "The project name for tagging resources"
  value       = var.project_name
}

output "s3_bucket_name" {
  description = "The name of the S3 bucket for Terraform state"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "dynamodb_table_name" {
  description = "The name of the DynamoDB table for Terraform state locking"
  value       = aws_dynamodb_table.terraform_locks.name
}

# Save outputs to local file
resource "local_file" "outputs" {
  filename = "terraform_outputs.json"
  content  = jsonencode({
    s3_bucket_name     = aws_s3_bucket.terraform_state.bucket
    dynamodb_table_name = aws_dynamodb_table.terraform_locks.name
    project_name       = var.project_name
    application_tag    = aws_servicecatalogappregistry_application.project.application_tag
    backend_config     = {
      bucket         = aws_s3_bucket.terraform_state.bucket
      key            = "setup/terraform.tfstate"
      region         = "us-east-1"
      dynamodb_table = aws_dynamodb_table.terraform_locks.name
      encrypt        = true
    }
  })
}

# Upload outputs file to S3 bucket
resource "aws_s3_object" "outputs" {
  bucket = aws_s3_bucket.terraform_state.bucket
  key    = "setup/terraform_outputs.json"
  source = local_file.outputs.filename
  etag   = md5(local_file.outputs.content)

  tags = merge(
    aws_servicecatalogappregistry_application.project.application_tag,
    {
      Project = var.project_name
    }
  )

  server_side_encryption = "AES256"
  content_type           = "application/json"
} 