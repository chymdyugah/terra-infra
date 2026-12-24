output "db_subnet_group_name" {
  value = aws_db_subnet_group.public.name
}

output "db_subnet_group_id" {
  value = aws_db_subnet_group.public.id
}
