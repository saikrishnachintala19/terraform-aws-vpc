locals {
  common_name="${var.project}-${var.environment}" #reboshop-dev
  common_tags={
    project= var.project
    environment= var.environment
    Terraform="true"
    Name=local.common_name
  }
  Az_name= slice(data.aws_availability_zones.available,0,2)
}
