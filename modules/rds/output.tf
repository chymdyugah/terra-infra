output "db_endpoint" {
  value = aws_db_instance.rds_instance.endpoint
}

output "port" {
  value = aws_db_instance.rds_instance.port
}

output "username" {
  value = aws_db_instance.rds_instance.username
}

output "db_name" {
  value = aws_db_instance.rds_instance.db_name
}

output "replica_endpoint" {
  value = try(aws_db_instance.replica_instance[0].endpoint, null)
}
