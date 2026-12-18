data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  name = "${var.project_name}-${var.environment}"
  azs = length(var.availability_zones) > 0 ? var.availability_zones : slice(
    data.aws_availability_zones.available.names,
    0,
    2
  )

  app_user_data = <<-EOF
    #!/bin/bash
    set -euxo pipefail
    dnf install -y nginx
    cat >/usr/share/nginx/html/index.html <<'HTML'
    <!DOCTYPE html>
    <html lang="en">
    <head><meta charset="utf-8"><title>AWS 3-tier starter</title></head>
    <body>
      <h1>Application tier is running</h1>
      <p>This page is served by an EC2 instance in a private subnet behind the Application Load Balancer.</p>
    </body>
    </html>
    HTML
    systemctl enable --now nginx
  EOF
}
