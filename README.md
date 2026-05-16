# IaC Core Cloud Project -Terraform on AWS

**Cloud Provider:**  AWS (ap-south-1 ) 
**IaC Tool:**  Terraform >= 1.5.0 
**Policy Engine:**  OPA via Conftest

## Project Overview

This project demonstrates a complete Infrastructure as Code implementation on Amazon Web Services using Terraform. The infrastructure is designed following cloud security, networking, automation, and governance best practices.

The project provisions a secure and modular AWS environment that includes:

1. Remote Terraform state management using S3 backend
2. State locking using DynamoDB
3. Custom VPC with public and private subnets and route table association
4. Internet Gateway and NAT Gateway configuration
5. EC2 web server deployment with automated Apache installation
6. Secure S3 bucket with encryption, versioning, and public access blocking
7. Private MySQL RDS database deployment
8. Policy-as-Code governance using OPA and Conftest
9. Terraform drift detection automation

The infrastructure is organized using reusable Terraform modules for:

> Network
> Compute
> Storage
> Database

This project follows DevOps and DevSecOps principles by implementing:

1. Infrastructure automation
2. Secure architecture design
3. Governance and compliance validation
4. Cost-control policies
5. Drift detection monitoring

## Architecture Diagram

Internet
    |
Internet Gateway
____|_________________________________________________
|                  VPC (10.0.0.0/16)                  |
|   _________________           __________________    | 
|  | Public Subnet 1 |         |  Public Subnet 2 |   | 
|  |  10.0.1.0/24    |         | 10.0.2.0/24      |   |
|  | (ap-south-1a)   |         |(ap-south-1b)     |   | 
|  |                 |         |                  |   |
|  |                 |         |                  |   |
|  |  EC2 Web        |         |                  |   |
|  | (t3.micro)      |         |                  |   |
|  |                 |         |                  |   |
|  |                 |         |                  |   |
|  | NAT Gateway     |         |                  |   |
|  |_________________|         | _________________|   | 
|   _________________           ___________________   | 
|  |                 |         |                  |   | 
|  |                 |         |                  |   |
|  |Private Subnet 1 |         | Private Subnet 2 |   | 
|  |10.0.11.0/24     |         | 10.0.12.0/24     |   |
|  |(ap-south-1a)    |         | (ap-south-1b)    |   |
|  |                 |         |                  |   |
|  |                 |         |                  |   |
|  |  RDS MySQL    <-|---------|-----             |   |
|  | (db.t3.micro)   |         |  (Multi-AZ SG)   |   |
|  |________________ |         |__________________|   |
|_____________________________________________________|


                     ____________
                    |  S3 Bucket |   
                    |(encrypted, |   
                    | versioned, |   
                    | private)   |   
                    |____________|

Remote State:
  S3 Bucket: pragya-tfstate-<ACCOUNT_ID>-ap-south-1
  DynamoDB Table: terraform-lock

## Project Structure

iac-core-cloud-project/
|
|--main.tf
|--provider.tf
|--variables.tf
|--outputs.tf
|--backend.tf
|--terraform.tfvars
|--.gitignore
|--README.md
|
|--policy/
|    |--terraform_policy.rego
|
|--scripts/
|    |--drift_detection.sh
|
|--modules/
|    |
|    |--network/
|    |    |--main.tf
|    |    |--variables.tf
|    |    |--outputs.tf
|    |
|    |--compute/
|    |    |--main.tf
|    |    |-- variables.tf
|    |    |--outputs.tf
|    |
|    |--storage/
|    |    |--main.tf
|    |    |--variables.tf
|    |    |--outputs.tf
|    |
|    |--database/
|    |    |--main.tf
|    |    |--variables.tf
|    |    |--outputs.tf

## Architecture Components
> Networking
  > Custom VPC
  > 2 Public Subnets
  > 2 Private Subnets
  > Internet Gateway
  > NAT Gateway
  > Route Tables and Associations
> Compute
  > Amazon Linux 2 EC2 Instance
  > Apache Web Server Installation using User Data
  > Security Group with restricted SSH access
> Storage
  > Secure S3 Bucket
  > Versioning Enabled
  > Server-side Encryption Enabled
  > Public Access Fully Blocked
> Database
  > MySQL RDS Instance
  > Private Subnet Deployment
  > Restricted Database Access using Security Groups
> Terraform Backend
  > Remote State Storage in S3
  > State Locking using DynamoDB
> Governance & Security
  > OPA/Rego Policies
  > Conftest Validation
    > SSH Exposure Prevention
    > Public RDS Prevention
    > S3 Public Access Prevention
    > EC2 Cost Control Policies
> Terraform Drift Detection Script
  > Infrastructure Validation

## Tools & Technologies Used
 > Terraform
 > AWS
 > OPA (Open Policy Agent)
 > Conftest
 > Bash Scripting
 > EC2
 > VPC
 > RDS
 > S3
 > DynamoDB

## Prerequisites
 __________________________________________________________________________________________________________
|   Tool	                      Minimum Version	                        Purpose                        |
| Terraform	                          >= 1.5.0	               Infrastructure provisioning using IaC       |
| Amazon Web Services CLI        	  >= 2.x	               AWS authentication and resource management  | 
| Git	                                  >= 2.x	               Version control and repository management   |
| Conftest (OPA)	                  Latest	               Terraform policy validation and governance  |
|__________________________________________________________________________________________________________|

## Run the following commands to verify that all required tools are installed successfully:
```bash
terraform -version
aws --version
git --version
conftest --version
```

## AWS Setup

### 1. Configure AWS CLI
```bash
aws configure
```
# Enter: Access Key ID, Secret Access Key, Region (ap-south-1), Output format (json)

### 2. Create Remote State Backend (one-time setup)

```bash
# Get your AWS Account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create S3 bucket for Terraform state
aws s3 mb s3://pragya-tfstate-$ACCOUNT_ID-ap-south-1 --region ap-south-1

# Enable versioning on the state bucket
aws s3api put-bucket-versioning \
--bucket pragya-tfstate-<ACCOUNT_ID>-ap-south-1 \
--versioning-configuration Status=Enabled \
--region ap-south-1

# Create DynamoDB table for state locking
aws dynamodb create-table \
--table-name terraform-lock \
--attribute-definitions AttributeName=LockID,AttributeType=S \
--key-schema AttributeName=LockID,KeyType=HASH \
--billing-mode PAY_PER_REQUEST \
--region ap-south-1
```
## Remote State
 ___________________________________________________________________________________________________
| Component            | Resource                                   |            Purpose            |
|----------------------|--------------------------------------------|-------------------------------|
| State file           | S3 bucket `pragya-tfstate-<ID>-ap-south-1` | Stores `.tfstate`             |
| State lock           | DynamoDB table `terraform-lock`            | Prevents concurrent applies   |
| State path           | `project3/terraform.tfstate`               | Key within the S3 bucket      |
|______________________|____________________________________________|_____________________________ _|


### 3. Create/describe an EC2 Key Pair 
```bash
aws ec2 describe-key-pairs --region ap-south-1 --query "KeyPairs[*].KeyName"
```

## Configuration

To find your public IP:
```bash
MY_IP=$(curl -s https://checkip.amazonaws.com)
echo $MY_IP
```

### terraform.tfvars

Create a `terraform.tfvars` file in the project root (this file is git-ignored):

```hcl
aws_region = "ap-south-1"
environment = "dev"
project_name = "iac-core-cloud"
my_ip = "<YOUR_PUBLIC_IP>/32"
db_username = "admin"
```

### DB Password (Sensitive - Never Put in tfvars)

Export the database password as an environment variable:
```bash
export TF_VAR_db_password="<DB_PASSWORD>"
echo $TF_VAR_db_password
```

## Deployment Steps

### Step 1 -Initialize Terraform
```bash
terraform init
```

### Step 2 -Format & Validate
```bash
terraform fmt -recursive
terraform validate
```

### Step 3 -Plan & Policy Check
```bash
# Generate plan
terraform plan -out=tfplan

# Export plan as JSON for OPA analysis
terraform show -json tfplan > tfplan.json

# Run policy checks (must pass before apply)
conftest test tfplan.json --policy policy/
```

### Step 4 - Apply
```bash
terraform apply tfplan
```

### Step 5 -Verify Outputs
```bash
terraform output
terraform output ec2_public_ip
```

Access the web server in your browser:
```
http://<ec2_public_ip>
```

## Security Best Practices Implemented
SSH access restricted to personal public IP only
RDS database deployed in private subnets
S3 bucket public access blocked
S3 encryption enabled
Sensitive variables handled using environment variables
Terraform state locking enabled
Governance policies enforced before deployment

## Policy-as-Code (OPA)

The file `policy/terraform_policy.rego` enforces the following rules before any `terraform apply`:
 ____________________________________________________________________________________________________________________
| Rule                        | Resource                                  | Description                             |
|                             |                                           |                                         |
| No world-open SSH           | `aws_security_group`                      | Port 22 must NOT be open to `0.0.0.0/0` |
| RDS not public              | `aws_db_instance`                         | `publicly_accessible` must be `false`   |
| S3 block public ACLs        | `aws_s3_bucket_public_access_block`       | `block_public_acls` must be `true`      |
| S3 block public policy      | `aws_s3_bucket_public_access_block`       | `block_public_policy` must be `true`    |
| S3 ignore public ACLs       | `aws_s3_bucket_public_access_block`       | `ignore_public_acls` must be `true`     |
| S3 restrict public buckets  | `aws_s3_bucket_public_access_block`       | `restrict_public_buckets` must be `true`|
| EC2 instance type           | `aws_instance`                            | Must use `t3.micro` for cost control    |
|_____________________________|___________________________________________|_________________________________________|

Run policy check manually:
```bash
conftest test tfplan.json --policy policy/
```

## Drift Detection

Drift occurs when real infrastructure diverges from the Terraform state (e.g., manual changes via Console).

Run the drift detection script:
```bash
./scripts/drift-detection.sh
```

**Exit Codes:**
- `0` - No drift. Infrastructure matches Terraform code.
- `2` - Drift detected. Run `terraform apply` to reconcile.
- `1` - Error occurred during check.

## Git Ignore

The `.gitignore` should contain:
```
.terraform/
*.tfstate
*.tfstate.backup
terraform.tfvars
tfplan
tfplan.json
.terraform.lock.hcl

```

## Teardown

To destroy all resources when done:
```bash
terraform destroy
```
Remote state S3 bucket and DynamoDB lock table were created manually, so delete them separately if no longer needed.

## Project Checklist

-  Remote state in S3 with DynamoDB locking
-  VPC with public and private subnets across 2 AZs
-  Internet Gateway + NAT Gateway
-  Route tables (public -> IGW, private -> NAT)
-  EC2 web server with Apache (HTTP accessible)
-  S3 bucket (encrypted, versioned, fully private)
-  RDS MySQL (private, not publicly accessible)
-  Modular Terraform structure (network / compute / storage / database)
-  Policy-as-Code with OPA/Conftest
-  Drift detection script
-  .gitignore (secrets excluded)
-  README with deployment instructions


