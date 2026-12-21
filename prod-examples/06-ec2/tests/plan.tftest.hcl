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
}

run "private_management" {
  command = plan
  assert {
    condition = (
      !aws_instance.host.associate_public_ip_address &&
      aws_instance.host.metadata_options[0].http_tokens == "required" &&
      aws_instance.host.root_block_device[0].encrypted &&
      aws_instance.host.subnet_id == var.network.app[0] &&
      length(aws_vpc_endpoint.ssm) == 2
    )
    error_message = "Use private SSM, encrypted storage and IMDSv2."
  }
}

run "reject_other_project" {
  command = plan
  variables {
    project = "other"
  }
  expect_failures = [var.network]
}
