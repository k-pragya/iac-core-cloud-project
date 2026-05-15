output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnet_1_id" {
  value = module.network.public_subnet_1_id
}

output "public_subnet_2_id" {
  value = module.network.public_subnet_2_id
}

output "private_subnet_1_id" {
  value = module.network.private_subnet_1_id
}

output "private_subnet_2_id" {
  value = module.network.private_subnet_2_id
}

output "ec2_public_ip" {
  value = module.compute.ec2_public_ip
}

output "ec2_security_group_id" {
  value = module.compute.ec2_security_group_id
}

output "s3_bucket_name" {
  value = module.storage.bucket_name
}

output "rds_endpoint" {
  value = module.database.rds_endpoint
}
