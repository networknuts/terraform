mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
  network = {
    account_id = "123456789012"
    name       = "nnstore-dev"
    region     = "ap-south-1"
    vpc_id     = "vpc-0123456789abcdef0"
    public     = ["subnet-00000001", "subnet-00000002"]
    app        = ["subnet-00000003", "subnet-00000004"]
    db         = ["subnet-00000005", "subnet-00000006"]
  }
  ami_id          = "ami-0123456789abcdef0"
  certificate_arn = "arn:aws:acm:ap-south-1:123456789012:certificate/00000000-0000-0000-0000-000000000000"
  client_cidr     = "203.0.113.42/32"
}

run "https_fleet" {
  command = plan
  assert {
    condition = (
      aws_lb.web.enable_deletion_protection &&
      aws_lb_listener.https.protocol == "HTTPS" &&
      aws_vpc_security_group_ingress_rule.https.cidr_ipv4 == var.client_cidr &&
      aws_autoscaling_group.app.min_size >= 2 &&
      aws_autoscaling_group.app.health_check_type == "ELB" &&
      aws_launch_template.app.metadata_options[0].http_tokens == "required"
    )
    error_message = "Preserve restricted HTTPS and a multi-instance health-checked fleet."
  }
}

run "reject_unrestricted_clients" {
  command = plan
  variables {
    client_cidr = "0.0.0.0/0"
  }
  expect_failures = [var.client_cidr]
}
