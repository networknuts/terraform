mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
  zones      = ["ap-south-1a", "ap-south-1b"]
}

run "isolated_by_default" {
  command = plan
  assert {
    condition = (
      length(aws_subnet.tier) == 6 &&
      length(distinct([for s in aws_subnet.tier : s.cidr_block])) == 6 &&
      alltrue([for s in aws_subnet.tier : !s.map_public_ip_on_launch]) &&
      length(aws_route.public) == 2 && length(aws_route.app) == 0 && length(aws_nat_gateway.app) == 0
    )
    error_message = "Expect six non-overlapping /24s and only two public default routes."
  }
}

run "per_zone_egress" {
  command = plan
  variables {
    enable_nat = true
  }
  assert {
    condition     = length(aws_nat_gateway.app) == 2 && length(aws_route.app) == 2 && length(aws_eip.nat) == 2
    error_message = "Application egress needs a NAT gateway, EIP and route in each zone."
  }
}

run "reject_duplicate_zone" {
  command = plan
  variables {
    zones = ["ap-south-1a", "ap-south-1a"]
  }
  expect_failures = [var.zones]
}

run "reject_public_network" {
  command = plan
  variables {
    vpc_cidr = "8.8.0.0/16"
  }
  expect_failures = [var.vpc_cidr]
}
