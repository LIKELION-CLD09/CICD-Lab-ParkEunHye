

/* module "spring_app" {
  source       = "./modules/app"
  namespace    = "tf-modular-lab"
  app_name     = var.app_name
  image        = var.image
  replicas     = var.replicas
  app_version  = "v1"
  ingress_host = "modular.localhost"
} */

locals {
  env          = terraform.workspace
  env_replicas = terraform.workspace == "prod" ? 3 : 1
}

module "spring_app" {
  source = "./modules/app"

  namespace    = "tf-app-${local.env}"
  app_name     = var.app_name
  image        = var.image
  replicas     = local.env_replicas
  app_version  = "v1-${local.env}"
  ingress_host = "${local.env}.tf.localhost"
}