resource "aws_vpc_peering_connection" "foo" {
  count = var.is_peering_required ? 1 : 0
  peer_vpc_id   = data.aws_vpc.default.id  #accepter
  vpc_id        = aws_vpc.main.id #requestor
  auto_accept = true # optional wether to accept peering (both vpcs need to be in same AWS account and region)
  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }
  tags = merge(
    var.vpc_peering_tags, {
        Name= "${local.common_name}-default"
    }
  )
}
resource "aws_route" "public" {
  count = var.is_peering_required ? 1 : 0
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id    
}

resource "aws_route" "private" {
  count = var.is_peering_required ? 1 : 0
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id    
}

resource "aws_route" "database" {
  count = var.is_peering_required ? 1 : 0
  route_table_id         = aws_route_table.database.id
  destination_cidr_block = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id    
}

resource "aws_route" "default" {
  count = var.is_peering_required ? 1 : 0
  route_table_id         = data.aaws_route_table.default.id
  destination_cidr_block = ver.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id    
}

