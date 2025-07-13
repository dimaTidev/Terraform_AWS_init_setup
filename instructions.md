## About
This is a terraform project to create a base infrastructure for another terraform to store its state and output files and safely lock it.

The terraform scripts should create an S3 bucket to another terraform project which will store data in it.

## Stack
- Terraform
- AWS

## The project folder
/Deployment_terraform_data_infra

## Goals
The current goals are:
1. [x] Create an AWS application using terraform. The TagFilters should have `Project = <project_name>`.
2. [x] Create an S3 bucket for Terraform remote state storage, with:
    - Server-side encryption (SSE)
    - Versioning enabled
    - Bucket policy to restrict access
    - Tag: `Project = <project_name>`
3. [x] Create a DynamoDB table for state locking, with:
    - Tag: `Project = <project_name>`
4. [x] Output the S3 bucket name, DynamoDB table name, the project tag for use in other Terraform projects and store the state file on the S3 bucket created.
    - The path on the S3 bucket should be `/setup/`
5. [ ] Create an IAM user or role for accessing the S3 bucket and DynamoDB table, and store the IAM credentials in the same S3 bucket as output.

Note: All the resources should have the same Project tag!

Important notes:
- Use state encryption
- Enable server-side encryption on the bucket


## Details
In this section put any details you asked me to clarify our goals.