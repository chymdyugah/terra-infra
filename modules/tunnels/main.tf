terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_customer_gateway" "this" {
  bgp_asn    = var.customer_bgn_asn
  ip_address = var.customer_public_ip
  type       = "ipsec.1"

  tags = {
    Name = var.cgw_name
  }
}

resource "aws_vpn_gateway" "this" {
  vpc_id = var.vpc_id

  tags = {
    Name = var.vpn_gw_name
  }
}

resource "aws_vpn_connection" "this" {
  customer_gateway_id                     = aws_customer_gateway.this.id
  outside_ip_address_type                 = "PublicIpv4"
  vpn_gateway_id                          = aws_vpn_gateway.this.id
  type                                    = "ipsec.1"
  static_routes_only                      = false
  preshared_key_storage                   = "SecretsManager"
  tunnel1_dpd_timeout_action              = var.tunnel1_dpd_timeout_action
  tunnel2_dpd_timeout_action              = var.tunnel2_dpd_timeout_action
  tunnel1_dpd_timeout_seconds             = var.tunnel1_dpd_timeout_seconds
  tunnel2_dpd_timeout_seconds             = var.tunnel2_dpd_timeout_seconds
  tunnel1_ike_versions                    = var.tunnel1_ike_versions
  tunnel2_ike_versions                    = var.tunnel2_ike_versions
  tunnel1_phase1_dh_group_numbers         = var.tunnel1_phase1_dh_group_numbers
  tunnel2_phase1_dh_group_numbers         = var.tunnel2_phase1_dh_group_numbers
  tunnel1_phase2_dh_group_numbers         = var.tunnel1_phase2_dh_group_numbers
  tunnel2_phase2_dh_group_numbers         = var.tunnel2_phase2_dh_group_numbers
  tunnel1_phase2_encryption_algorithms   = var.tunnel1_phase2_encryption_algorithms
  tunnel2_phase2_encryption_algorithms   = var.tunnel2_phase2_encryption_algorithms
  tunnel1_phase2_integrity_algorithms    = var.tunnel1_phase2_integrity_algorithms
  tunnel2_phase2_integrity_algorithms    = var.tunnel2_phase2_integrity_algorithms
  tunnel1_phase1_lifetime_seconds        = var.tunnel1_phase1_lifetime_seconds
  tunnel2_phase1_lifetime_seconds        = var.tunnel2_phase1_lifetime_seconds
  tunnel1_phase2_lifetime_seconds        = var.tunnel1_phase2_lifetime_seconds
  tunnel2_phase2_lifetime_seconds        = var.tunnel2_phase2_lifetime_seconds
  tunnel1_startup_action                 = var.tunnel1_startup_action
  tunnel2_startup_action                 = var.tunnel2_startup_action
  tunnel1_log_options {
    cloudwatch_log_options {
      bgp_log_enabled = true
      bgp_log_group_arn = aws_cloudwatch_log_group.tunnel1_bgn_log_group.arn
      bgp_log_output_format = "json"
      log_enabled = true
      log_group_arn = aws_cloudwatch_log_group.tunnel1_log_group.arn
      log_output_format = "json"
    }
  }
  tunnel2_log_options {
    cloudwatch_log_options {
      bgp_log_enabled = true
      bgp_log_group_arn = aws_cloudwatch_log_group.tunnel2_bgn_log_group.arn
      bgp_log_output_format = "json"
      log_enabled = true
      log_group_arn = aws_cloudwatch_log_group.tunnel2_log_group.arn
      log_output_format = "json"
    }
  }

  tags = {
    Name = "terraform_ipsec_vpn_example"
  }
}

resource "aws_cloudwatch_log_group" "tunnel1_bgn_log_group" {
  name = var.tunnel1_bgn_log_group_name
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "tunnel1_log_group" {
  name = var.tunnel1_log_group_name
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "tunnel2_bgn_log_group" {
  name = var.tunnel2_bgn_log_group_name
  retention_in_days = 365
}

resource "aws_cloudwatch_log_group" "tunnel2_log_group" {
  name = var.tunnel2_log_group_name
  retention_in_days = 365
}

resource "aws_route" "this" {
  for_each = {for id in var.route_table_ids: id => id}

  route_table_id              = each.key
  destination_cidr_block      = var.customer_network_cidr
  gateway_id                  = aws_vpn_gateway.this.id
}
