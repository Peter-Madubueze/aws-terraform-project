output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs of the public web-tier subnets."
  value       = aws_subnet.public[*].id
}

output "private_app_subnet_ids" {
  description = "IDs of the private application-tier subnets."
  value       = aws_subnet.private_app[*].id
}

output "private_db_subnet_ids" {
  description = "IDs of the private database-tier subnets."
  value       = aws_subnet.private_db[*].id
}

output "web_security_group_id" {
  description = "Security group ID for the web tier load balancer."
  value       = aws_security_group.web.id
}

output "app_security_group_id" {
  description = "Security group ID for the application tier."
  value       = aws_security_group.app.id
}

output "db_security_group_id" {
  description = "Security group ID for the database tier."
  value       = aws_security_group.db.id
}

output "alb_dns_name" {
  description = "Public DNS name of the Application Load Balancer."
  value       = aws_lb.web.dns_name
}

output "app_instance_ids" {
  description = "IDs of the application-tier EC2 instances."
  value       = aws_instance.app[*].id
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint hostname and port."
  value       = aws_db_instance.main.endpoint
}

output "rds_master_user_secret_arn" {
  description = "Secrets Manager ARN of the RDS master user secret created by AWS."
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
