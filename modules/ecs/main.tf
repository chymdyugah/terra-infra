terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "random_id" "sg_prefix" {
  byte_length = 8
}

locals {
  create_task_sg = var.task_sg_id == null ? true : false
  create_alb_sg = var.alb_sg_id == null ? true : false
}

resource "aws_security_group" "ecs_service_sg" {
  count = local.create_task_sg ? 1 : 0

  name = var.task_sg_name != null ? var.task_sg_name : "${var.name}-task-sg-${random_id.sg_prefix.hex}"
  vpc_id = var.vpc_id

  tags = {
    Name = var.task_sg_name != null ? var.task_sg_name : "${var.name}-task-sg-${random_id.sg_prefix.hex}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_egress_rule" "task_rule" {
  count = local.create_task_sg ? 1 : 0

  security_group_id = aws_security_group.ecs_service_sg[0].id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "task_rule" {
  for_each = local.create_task_sg ? var.task_sg_ingress_rules : {}
  
  security_group_id = aws_security_group.ecs_service_sg[0].id
  cidr_ipv4   = lookup(each.value, "cidr_ipv4", null)
  from_port   = each.value.from_port
  ip_protocol = each.value.ip_protocol
  to_port     = each.value.to_port
  referenced_security_group_id = each.value.use_alb_sg == true ? aws_security_group.alb_sg[0].id : lookup(each.value, "referenced_security_group_id", null)
}

resource "random_id" "alb_prefix" {
  byte_length = 8
}

resource "aws_security_group" "alb_sg" {
  count = local.create_alb_sg ? 1 : 0

  name = var.alb_sg_name != null ? var.task_sg_name : "${var.name}-alb-sg-${random_id.alb_prefix.hex}"
  vpc_id = var.vpc_id

  tags = {
    Name = var.alb_sg_name != null ? var.task_sg_name : "${var.name}-alb-sg-${random_id.alb_prefix.hex}"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_egress_rule" "this" {
  count = local.create_alb_sg ? 1 : 0 

  security_group_id = aws_security_group.alb_sg[0].id
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "this" {
  for_each = local.create_alb_sg ? var.alb_sg_ingress_rules : {}

  security_group_id = aws_security_group.alb_sg[0].id
  cidr_ipv4   = lookup(each.value, "cidr_ipv4", null)
  from_port   = each.value.from_port
  ip_protocol = each.value.ip_protocol
  to_port     = each.value.to_port
  referenced_security_group_id = lookup(each.value, "referenced_security_group_id", null)
}

locals {
  service_sg_id = local.create_task_sg ? aws_security_group.ecs_service_sg[0].id : var.task_sg_id
  alb_sg_id = local.create_alb_sg ? aws_security_group.alb_sg[0].id : var.alb_sg_id
}

# ALB
resource "aws_lb" "ecs_alb" {
  name = var.alb_name != null ? var.alb_name : "${var.name}-alb"
  load_balancer_type = "application"
  security_groups = [local.alb_sg_id]
  subnets = var.internal ? var.private_subnets : var.public_subnets
  internal = var.internal
  client_keep_alive = var.client_keep_alive
  idle_timeout = var.idle_timeout
}

resource "random_string" "tg_prefix" {
  length           = 6
  special          = false
}

# Target Group
resource "aws_lb_target_group" "ecs_tg" {
  name = var.target_group_name != null ? var.target_group_name : "${var.name}-${random_string.tg_prefix.id}-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = var.vpc_id
  target_type = "ip"


  health_check {
    path = var.health_check_path
    interval = 30
    timeout = 5
    healthy_threshold = 2
    unhealthy_threshold = 2
    matcher = "200"
  }

  lifecycle {
    create_before_destroy = true
  }
}


# Listener
resource "aws_lb_listener" "ecs_listener" {
  for_each = var.listener_ports

  load_balancer_arn = aws_lb.ecs_alb.arn
  port = each.key
  protocol = each.value.protocol
  ssl_policy = each.value.needs_ssl ? "ELBSecurityPolicy-2016-08" : ""


  default_action {
    type = "forward" 
    target_group_arn = aws_lb_target_group.ecs_tg.arn
  }
}

resource "aws_lb_listener_certificate" "this" {
  for_each = {for k, v in var.listener_ports: k => v if v.needs_ssl}

  listener_arn    = aws_lb_listener.ecs_listener[each.key].arn
  certificate_arn = each.value.certificate_arn
}

# Task Definition
resource "aws_ecs_task_definition" "ecs_task" {
  family                   = "${var.name}-task"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.cpu
  memory                   = var.memory
  network_mode             = "awsvpc"
  execution_role_arn       = var.execution_role_arn
  task_role_arn            = var.task_role_arn
  container_definitions    = jsonencode(var.container_definitions)

  # lifecycle {
  #   prevent_destroy = true
  # }
}


# ECS Service
resource "aws_ecs_service" "ecs_service" {
  name = var.service_name != null ? var.service_name : "${var.name}-service"
  cluster = var.cluster_id
  task_definition = aws_ecs_task_definition.ecs_task.arn
  desired_count = var.desired_count
  launch_type = "FARGATE"
  availability_zone_rebalancing = "ENABLED"
  enable_execute_command = true
  health_check_grace_period_seconds = var.health_check_grace_period_seconds

  network_configuration {
    subnets = var.private_subnets
    security_groups = [local.service_sg_id]
  }


  load_balancer {
    target_group_arn = aws_lb_target_group.ecs_tg.arn
    container_name = var.alb_container_name
    container_port = var.alb_container_port
  }

  deployment_circuit_breaker {
    enable = true
    rollback = true
  }

  lifecycle {
    ignore_changes = [ task_definition ]
  }

  depends_on = [ aws_lb_listener.ecs_listener ]
}
