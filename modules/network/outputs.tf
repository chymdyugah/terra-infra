output "vpc_id" {
  value = aws_vpc.dev-vpc.id
}

output "public_subnets" {
  value = aws_subnet.public[*].id
}

output "private_subnets" {
  value = aws_subnet.private[*].id
}

output "cidr_ipv4" {
  value = aws_vpc.dev-vpc.cidr_block
}