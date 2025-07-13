# Terraform Base Infrastructure Setup

## About
This is a terraform project to create a base infrastructure for another terraform to store its state and output files and safely lock it.
It will create:
- AWS myApplication - for resources aggregation
- S3 bucket - for storing all the states
- DynamoDB - for locking

The state file and output of this project will be stored in the created S3 Bucket. The migration from local to the S# bucket in the deployment steps.

## Prerequisites
- AWS CLI configured with appropriate credentials
- Terraform CLI installed
- AWS region set (default: us-east-1)

## Step-by-Step Deployment Guide

### Step 1: Initial Setup
```bash
# Initialize Terraform
terraform init
```

### Step 2: Review Configuration
```bash
# Review the plan before applying
terraform plan
```

### Step 3: Deploy Infrastructure
```bash
# Apply the configuration to create resources
terraform apply
```

### Step 4: Get Resource Names
After successful apply, note the outputs:
```bash
# View outputs to get actual resource names
terraform output
```

### The next steps are optional and only if you want to migrate the state into the same bucket.

### Step 5: Update Backend Configuration
1. **Update providers.tf**: Replace placeholder values with actual resource names:
   ```hcl
   backend "s3" {
     bucket         = "<BUCKET_NAME>"
     ...
     dynamodb_table = "<DYNAMODB_NAME>"
     ...
   }
   ```
2. **Comment out the local backend setup** in `providers.tf` (add the `#` comments)
   ```hcl
   backend "local" {
     path = "terraform.tfstate"
   }
   ```

3. **Uncomment the backend block** in `providers.tf` (remove the `#` comments)

### Step 6: Migrate State to S3
```bash
# Migrate local state to S3 bucket
terraform init -migrate-state
```

### Step 7: Verify State Migration
```bash
# Verify state is now stored in S3
terraform show
```

## Output Files
- **Local**: `terraform_outputs.json` - Contains all outputs and backend configuration
- **S3**: `setup/terraform_outputs.json` - Uploaded to S3 bucket after each apply

## Using This Infrastructure for Other Projects
1. Download `terraform_outputs.json` from S3 bucket
2. Use the `backend_config` section in your other Terraform projects
3. Update the `key` path for your specific project (e.g., `project1/terraform.tfstate`)

## Cleanup

### Step 1: Migrate the state to local files
Undo Step 5 from the deployment steps
```bash
# Migrate S3 bucket state to local
terraform init -migrate-state
```

### Step 2: Empty the bucket
Go to AWS and manualy empty the bucket

### Step 3: Destroy infra
```bash
# Destroy all resources (use with caution)
terraform destroy
```

## Troubleshooting
- **State migration fails**: Ensure S3 bucket and DynamoDB table exist before migration
- **Permission errors**: Verify AWS credentials have appropriate permissions
- **Backend configuration errors**: Double-check resource names in backend configuration