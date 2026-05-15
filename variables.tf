variable "aws_region" {
  default = "ap-south-1"
}

variable "environment" {
  default = "dev"
}

variable "project_name" {
  default = "iac-core-cloud"
}

variable "my_ip" {
  description = "Your public IP for SSH access"
  type        = string
}

variable "db_username" {
  default = "admin"
}

variable "db_password" {
  description = "RDS password"
  type        = string
  sensitive   = true
}
