module "network" {
  source       = "./modules/network"
  project_name = var.project_name
  environment  = var.environment
}

module "compute" {
  source           = "./modules/compute"
  project_name     = var.project_name
  environment      = var.environment
  vpc_id           = module.network.vpc_id
  public_subnet_id = module.network.public_subnet_1_id
  my_ip            = var.my_ip
}

module "storage" {
  source       = "./modules/storage"
  project_name = var.project_name
  environment  = var.environment
}

module "database" {
  source                = "./modules/database"
  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.network.vpc_id
  private_subnet_1_id   = module.network.private_subnet_1_id
  private_subnet_2_id   = module.network.private_subnet_2_id
  ec2_security_group_id = module.compute.ec2_security_group_id
  db_username           = var.db_username
  db_password           = var.db_password
}

