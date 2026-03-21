# live/dev/main.tf

module "vpc" {
  source = "../../modules/vpc"

  name = "dev"
  environment = "dev"
}
