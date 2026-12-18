# AWS Terraform 3-Tier Starter

This repository contains a working Terraform configuration for a basic AWS 3-tier architecture. It creates a VPC with public and private subnets across two Availability Zones, security groups for the web, application, and database tiers, an internet-facing Application Load Balancer, Amazon EC2 application instances, and an Amazon RDS for MySQL database.

The stack is intentionally small so it can be initialized, planned, applied, and destroyed as a learning or portfolio project. It does not hardcode AWS credentials or database passwords.

## Architecture

Traffic flows from the internet to the web tier, then to the application tier, then to the database tier:

1. **Web tier (public subnets)**  
   An Application Load Balancer listens on HTTP port 80 and forwards requests to healthy application instances.

2. **Application tier (private subnets)**  
   Amazon Linux 2023 EC2 instances run nginx and serve a simple page. The instances have no public IP addresses. Outbound internet access for package installation goes through a single NAT gateway.

3. **Database tier (private subnets)**  
   Amazon RDS for MySQL runs in isolated database subnets. Only the application security group can connect on port 3306. AWS generates the master password and stores it in AWS Secrets Manager.

```
Internet
   |
Internet gateway
   |
Public subnets (2 AZs) ---- Application Load Balancer  [web security group]
   |
NAT gateway
   |
Private app subnets (2 AZs) ---- EC2 instances         [app security group]
   |
Private DB subnets (2 AZs) ----- RDS MySQL             [db security group]
```

### Resources created

| Layer | Resources |
| --- | --- |
| Network | VPC, internet gateway, NAT gateway, Elastic IP, public route table, private route table, 2 public subnets, 2 private application subnets, 2 private database subnets |
| Web | Application Load Balancer, HTTP listener, target group, web security group |
| Application | EC2 instances (default: 2), application security group |
| Database | RDS MySQL instance, DB subnet group, database security group, Secrets Manager master-user secret managed by RDS |

Default CIDR layout:

- VPC: `10.0.0.0/16`
- Public subnets: `10.0.1.0/24`, `10.0.2.0/24`
- Private application subnets: `10.0.11.0/24`, `10.0.12.0/24`
- Private database subnets: `10.0.21.0/24`, `10.0.22.0/24`

## Repository layout

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and AWS provider version constraints |
| `providers.tf` | AWS provider configuration and default tags |
| `variables.tf` | Input variables |
| `locals.tf` | Naming, Availability Zone selection, AMI lookup, and EC2 user data |
| `vpc.tf` | VPC, subnets, gateways, and routing |
| `security_groups.tf` | Web, application, and database security groups and rules |
| `alb.tf` | Application Load Balancer, listener, and target group |
| `compute.tf` | Application-tier EC2 instances |
| `rds.tf` | RDS subnet group and MySQL instance |
| `outputs.tf` | Useful stack outputs |
| `terraform.tfvars.example` | Sample variable values with no secrets |
| `.gitignore` | Ignores Terraform state, `.terraform/`, and `*.tfvars` files |

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) 1.5 or later
- An AWS account
- AWS credentials configured locally, for example with the AWS CLI (`aws configure`) or environment variables (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and optionally `AWS_SESSION_TOKEN`)
- IAM permissions to create VPC, EC2, Elastic Load Balancing, RDS, and Secrets Manager resources

Do not commit credentials, `terraform.tfvars` files, or Terraform state.

## Usage

Clone the repository and work from its root directory.

### 1. Initialize

```bash
terraform init
```

This downloads the AWS provider. The configuration uses the local backend, so no remote state bucket is required.

### 2. Validate

```bash
terraform fmt -check
terraform validate
```

### 3. Review a plan

Optional: copy the example values if you want to override defaults.

```bash
cp terraform.tfvars.example terraform.tfvars
```

`terraform.tfvars` is gitignored. Keep secrets out of that file; this stack does not need a database password in variables.

```bash
terraform plan
```

### 4. Apply

```bash
terraform apply
```

Review the plan, then confirm. After apply, open the load balancer DNS name:

```bash
terraform output alb_dns_name
```

The first request can take a few minutes while the instances finish installing nginx and the target group health checks pass.

Retrieve the RDS endpoint and the Secrets Manager secret ARN:

```bash
terraform output rds_endpoint
terraform output rds_master_user_secret_arn
```

### 5. Destroy

Destroy the stack when you are finished so AWS charges stop:

```bash
terraform destroy
```

## Variables

| Name | Default | Description |
| --- | --- | --- |
| `aws_region` | `us-east-1` | AWS region for the stack |
| `project_name` | `aws-3tier` | Prefix for resource names and tags |
| `environment` | `dev` | Environment name used in resource names and tags |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `availability_zones` | `[]` | Optional explicit AZ list; empty selects the first two available zones |
| `public_subnet_cidrs` | `["10.0.1.0/24", "10.0.2.0/24"]` | Public web-tier subnet CIDRs |
| `private_app_subnet_cidrs` | `["10.0.11.0/24", "10.0.12.0/24"]` | Private application-tier subnet CIDRs |
| `private_db_subnet_cidrs` | `["10.0.21.0/24", "10.0.22.0/24"]` | Private database-tier subnet CIDRs |
| `allowed_http_cidr` | `0.0.0.0/0` | CIDR allowed to reach the load balancer on port 80 |
| `instance_type` | `t3.micro` | Application EC2 instance type |
| `app_instance_count` | `2` | Number of application EC2 instances |
| `key_name` | `null` | Optional existing EC2 key pair; instances launch without SSH keys by default |
| `db_name` | `appdb` | Initial RDS database name |
| `db_username` | `appadmin` | RDS master username |
| `db_engine_version` | `8.4` | RDS MySQL engine version |
| `db_instance_class` | `db.t3.micro` | RDS instance class |
| `db_allocated_storage` | `20` | RDS allocated storage in GiB |
| `db_multi_az` | `false` | RDS Multi-AZ; left off by default to reduce cost |

## Outputs

| Name | Description |
| --- | --- |
| `vpc_id` | VPC ID |
| `public_subnet_ids` | Public web-tier subnet IDs |
| `private_app_subnet_ids` | Private application-tier subnet IDs |
| `private_db_subnet_ids` | Private database-tier subnet IDs |
| `web_security_group_id` | Web-tier security group ID |
| `app_security_group_id` | Application-tier security group ID |
| `db_security_group_id` | Database-tier security group ID |
| `alb_dns_name` | Public DNS name of the Application Load Balancer |
| `app_instance_ids` | Application EC2 instance IDs |
| `rds_endpoint` | RDS MySQL endpoint |
| `rds_master_user_secret_arn` | Secrets Manager ARN for the RDS master user secret |

## Cost awareness

This starter stack creates billable AWS resources. Approximate always-on costs in `us-east-1` with the default sizes include:

- NAT gateway hourly charge plus data processing
- Application Load Balancer hourly charge plus LCUs
- Two `t3.micro` EC2 instances and gp3 root volumes
- One `db.t3.micro` RDS MySQL instance and storage
- A public IPv4 address on the NAT gateway

Free Tier eligibility depends on the account. NAT gateways and Application Load Balancers are common sources of unexpected charges. Run `terraform destroy` after testing, and check the AWS Billing console for current prices.

The default design uses one NAT gateway and a Single-AZ RDS instance to keep the sample inexpensive. That is suitable for a demo, not for production high availability.

## Security notes

- Database credentials are not stored in this repository. RDS creates the master password in AWS Secrets Manager.
- Application instances are in private subnets and accept HTTP only from the load balancer security group.
- RDS accepts MySQL only from the application security group and is not publicly accessible.
- EC2 instances require IMDSv2.
- HTTP is used on the load balancer to keep the starter simple. Add an ACM certificate and an HTTPS listener before using this pattern for a public production site.

## License

This project is provided as sample infrastructure-as-code for learning and demonstration.
