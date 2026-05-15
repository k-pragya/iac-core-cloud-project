terraform {
  backend "s3" {
    bucket         = "pragya-tfstate-375864262426-ap-south-1"
    key            = "project3/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-lock"
  }
}
