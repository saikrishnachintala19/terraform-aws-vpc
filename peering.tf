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
