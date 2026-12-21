locals {
  zones = { for index, zone in var.zones : zone => index }
  # Reserve blocks of 16 /24s for each tier. The database tier never routes to NAT.
  offsets = { public = 0, app = 16, db = 32 }
  subnets = merge([
    for tier, offset in local.offsets : {
      for zone, index in local.zones : "${tier}-${zone}" => {
        zone = zone
        cidr = cidrsubnet(var.vpc_cidr, 8, offset + index)
      }
    }
  ]...)
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = { Name = local.name }
}

resource "aws_subnet" "tier" {
  for_each                = local.subnets
  vpc_id                  = aws_vpc.main.id
  availability_zone       = each.value.zone
  cidr_block              = each.value.cidr
  map_public_ip_on_launch = false
  tags                    = { Name = "${local.name}-${each.key}" }
}

resource "aws_route_table" "tier" {
  for_each = local.subnets
  vpc_id   = aws_vpc.main.id
  tags     = { Name = "${local.name}-${each.key}" }
}

resource "aws_route_table_association" "tier" {
  for_each       = local.subnets
  subnet_id      = aws_subnet.tier[each.key].id
  route_table_id = aws_route_table.tier[each.key].id
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags   = { Name = local.name }
}

resource "aws_route" "public" {
  for_each               = local.zones
  route_table_id         = aws_route_table.tier["public-${each.key}"].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_eip" "nat" {
  for_each = var.enable_nat ? local.zones : {}
  domain   = "vpc"
  tags     = { Name = "${local.name}-nat-${each.key}" }
}

resource "aws_nat_gateway" "app" {
  for_each      = aws_eip.nat
  allocation_id = each.value.id
  subnet_id     = aws_subnet.tier["public-${each.key}"].id
  tags          = { Name = "${local.name}-${each.key}" }
  depends_on    = [aws_internet_gateway.main]
}

resource "aws_route" "app" {
  for_each               = aws_nat_gateway.app
  route_table_id         = aws_route_table.tier["app-${each.key}"].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = each.value.id
}
