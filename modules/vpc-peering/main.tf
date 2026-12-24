terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

locals {
  peering_connection_id = var.create_connection ? aws_vpc_peering_connection.this[0].id : var.peering_id
}

resource "aws_vpc_peering_connection" "this" {
  count = var.create_connection ? 1 : 0

  peer_owner_id = var.acceptor_owner_id
  peer_vpc_id   = var.acceptor_vpc_id
  vpc_id        = var.requester_vpc_id

  tags = {
    Name = var.peering_name
  }
}

resource "aws_route" "requester_routes" {
  for_each = {for id in var.requester_route_table_ids : id => id}

  route_table_id            = each.key
  destination_cidr_block    = var.acceptor_cidr_block
  vpc_peering_connection_id = local.peering_connection_id
}

resource "aws_vpc_peering_connection_accepter" "this" {
  count = var.accept_connection ? 1 : 0

  vpc_peering_connection_id = local.peering_connection_id
  auto_accept               = true
}

resource "aws_route" "acceptor_routes" {
  for_each = {for id in var.acceptor_route_table_ids : id => id}

  route_table_id            = each.key
  destination_cidr_block    = var.requester_cidr_block
  vpc_peering_connection_id = local.peering_connection_id
}
