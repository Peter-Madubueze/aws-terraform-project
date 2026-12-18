resource "aws_instance" "app" {
  count = var.app_instance_count

  ami                    = data.aws_ami.al2023.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private_app[count.index % length(aws_subnet.private_app)].id
  vpc_security_group_ids = [aws_security_group.app.id]
  key_name               = var.key_name
  user_data              = local.app_user_data

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
  }

  tags = {
    Name = "${local.name}-app-${count.index + 1}"
    Tier = "application"
  }

  depends_on = [aws_nat_gateway.main]
}
