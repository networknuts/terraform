data "aws_ssm_parameter" "al2023" {
  count           = var.ami_id == null ? 1 : 0
  name            = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
  with_decryption = false
}

resource "aws_iam_role" "host" {
  name_prefix = "${local.name}-ssm-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.host.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "host" {
  name_prefix = "${local.name}-host-"
  role        = aws_iam_role.host.name
}

resource "aws_instance" "host" {
  ami                         = var.ami_id != null ? var.ami_id : data.aws_ssm_parameter.al2023[0].value
  instance_type               = "t3.micro"
  subnet_id                   = var.network.app[0]
  associate_public_ip_address = false
  vpc_security_group_ids      = compact([aws_security_group.host.id, var.database_client_sg])
  iam_instance_profile        = aws_iam_instance_profile.host.name

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags       = { Name = "${local.name}-operations" }
  depends_on = [aws_iam_role_policy_attachment.ssm, aws_vpc_endpoint.ssm]
}
