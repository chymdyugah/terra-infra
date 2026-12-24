output "ecs_execution_role_arn" {
  value = module.iam_infra.ecs_execution_role_arn
}
output "ecs_task_role_arn" {
  value = module.iam_infra.ecs_task_role_arn
}

output "old_ecs_execution_role_arn" {
  value = module.ecsTaskExecutionRole.arn
}

output "n8n_ec2_ip" {
  value = module.n8n.public_ip
}

output "testLambda-role-tdismxmm_role_arn" {
  value = module.testLambda-role-tdismxmm.arn
}

output "rds_monitoring_role_arn" {
  value = module.rds-monitoring-role.arn
}

output "ecsInstanceRole" {
  value = module.ecsInstanceRole
}

output "signoz-volume-expansion-role" {
  value = module.signoz-volume-expansion-role
}

output "WazuhInstanceRole" {
  value = module.WazuhInstanceRole
}
