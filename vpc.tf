resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true #optional we set as a true than we are able to use the dns names 
  tags=merge(
    var.vpc_tags,local.common_tags)
}
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id # attched vpc to internet gateway
  tags = merge(var.igw_tags,local.common_tags)
}
