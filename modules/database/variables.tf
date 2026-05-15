variable "project_name" {}
variable "environment" {}
variable "vpc_id" {}
variable "private_subnet_1_id" {}
variable "private_subnet_2_id" {}
variable "ec2_security_group_id" {}
variable "db_username" {}
variable "db_password" {
  sensitive = true
}
