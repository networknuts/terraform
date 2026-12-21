module "state" {
  source = "../../modules/private-bucket"
  prefix = "${local.name}-state-"
}
