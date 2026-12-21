output "network" {
  description = "Pass this object as TF_VAR_network to compute, web or database stacks."
  value = {
    account_id = var.account_id
    region     = var.region
    name       = local.name
    vpc_id     = aws_vpc.main.id
    public     = [for z in var.zones : aws_subnet.tier["public-${z}"].id]
    app        = [for z in var.zones : aws_subnet.tier["app-${z}"].id]
    db         = [for z in var.zones : aws_subnet.tier["db-${z}"].id]
  }
}
