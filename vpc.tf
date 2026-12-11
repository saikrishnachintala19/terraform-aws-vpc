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

resource "aws_db_subnet_group" "roboshop" {
  name       = "local.common_name"
  subnet_ids = aws_subnet.database

  tags = local.common_tags
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.public_aws_route_table,
    local.common_tags, {
     Name= "${local.common_name}-public" #roboshop-dev-public
    }
  )
}

resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.public_aws_route_table,
    local.common_tags, {
     Name= "${local.common_name}-private" #roboshop-dev-private
    }
  )
}


resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.public_aws_route_table,
    local.common_tags, {
     Name= "${local.common_name}-database" #roboshop-dev-database
    }
  )
}

resource "aws_route_table_association" "public_assoc" {
  count = length(var.public_subnet_ciders)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "private_assoc" {
  count = length(var.private_subnet_ciders)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_route_table_association" "database_assoc" {
  count = length(var.database_subnet_ciders)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database_rt.id
}

resource "aws_eip" "nat" {
  domain   = "vpc"
  tags = merge(
    var.eip_tags,
    local.common_tags,{
      Name="${local.common_name}-nat"
    }
  )
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.aws_nat_gateway,
    local.common_tags
  ) 

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.main]
}


resource "aws_route" "public_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route" "private_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_nat_gateway.main.id
}

resource "aws_route" "database_internet_access" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_nat_gateway.main.id
}

