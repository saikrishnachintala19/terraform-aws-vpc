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
resource "aws_subnet" "public" {
  count=length(var.public_subnet_ciders)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_ciders[count.index]
  availability_zone =local.Az_name[count.index]
  map_public_ip_on_launch = true
  tags = merge(var.public_subnet_tags,local.common_tags,
  {
    Name= "${local.common_name}-public-${split("-",local.Az_name[count.index])[2]}" #roboshop-dev-public-1a
  }
  )
}

resource "aws_subnet" "private" {
  count=length(var.private_subnet_ciders)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_ciders[count.index]
  availability_zone =local.Az_name[count.index]
  tags = merge(var.private_subnet_tags,local.common_tags,
  {
    Name= "${local.common_name}-public-${split("-",local.Az_name[count.index])[2]}" #roboshop-dev-private-1a
  }
  )
}

resource "aws_subnet" "database" {
  count=length(var.database_subnet_ciders)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_ciders[count.index]
  availability_zone =local.Az_name[count.index]
  tags = merge(var.database_subnet_tags,local.common_tags,
  {
    Name= "${local.common_name}-database-${split("-",local.Az_name[count.index])[2]}" #roboshop-dev-private-1a
  }
  )
}