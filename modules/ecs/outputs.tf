output "alb_dns_name" {
  value = aws_lb.ecs_alb.dns_name
}

output "service_name" {
  value = aws_ecs_service.ecs_service.name
}

output "alb_arn" {
  value = aws_lb.ecs_alb.arn
}

output "alb_listener_arns" {
  value = [for listener in aws_lb_listener.ecs_listener: listener.arn]
}
