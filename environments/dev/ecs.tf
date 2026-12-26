# Provision an ECS cluster
resource "aws_ecs_cluster" "devClusterr" {
  provider = aws.use1

  name = "chymdy-devCluster"
  configuration {
    execute_command_configuration {
      logging = "NONE"
    }
  }
}

module "be_service" {
  source = "../../modules/terraform-aws-ecs-6.8.0/modules/service"
  # version = "6.8.0"
  providers = {
    aws = aws.use1
  }

  create_security_group          = false
  create_iam_role                = false
  create_infrastructure_iam_role = false
  create_task_exec_iam_role      = false
  create_task_exec_policy        = false
  create_tasks_iam_role          = false

  assign_public_ip              = true
  autoscaling_policies          = {}
  availability_zone_rebalancing = "ENABLED"
  cluster_arn                   = aws_ecs_cluster.devClusterr.arn
  container_definitions = {
    notification = {
      cloudwatch_log_group_name              = "/ecs/be-service"
      cloudwatch_log_group_retention_in_days = 365
      cpu                                    = 1536
      memory                                 = 3584
      memoryReservation : 3072,
      essential   = true
      environment = []
      image       = "${module.ecr_app_be.repository_url}:latest"
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          awslogs-group         = "/ecs/be-service"
          awslogs-region        = "us-east-1"
          awslogs-stream-prefix = "ecs"
          awslogs-create-group  = "true"
          mode                  = "non-blocking"
          max-buffer-size       = "25m"

        }
      }
      name = "be-container"
      portMappings = [
        {
          appProtocol   = "http"
          hostPort      = 8080
          name          = "be-container-8080-tcp"
          containerPort = 8080
          protocol      = "tcp"
        }
      ]
      readonlyRootFilesystem = false
      systemControls         = []
      user                   = "root"
      volumesFrom            = []
    }
  }
  cpu                                = 1024
  deployment_minimum_healthy_percent = 100
  desired_count                      = 1
  enable_autoscaling                 = false
  enable_execute_command             = true
  enable_fault_injection             = false
  family                             = "be-service"
  force_delete                       = true
  health_check_grace_period_seconds  = 300
  ignore_task_definition_changes     = true
  memory                             = 3072
  name                               = "be-service"
  scheduling_strategy                = "REPLICA"
  security_group_ids                 = [module.chymdy-webflow-sg.security_group_id]
  subnet_ids                         = module.dev-network.private_subnets
  task_exec_iam_role_arn             = module.ecsTaskExecutionRole.arn
  tasks_iam_role_arn                 = module.ecsTaskExecutionRole.arn

  deployment_circuit_breaker = {
    enable   = true
    rollback = true
  }

  load_balancer = {
    nlb = {
      container_name   = "be-container"
      container_port   = 8080
      target_group_arn = module.be_alb.target_groups["be-alb-tg"].arn
    }
  }
}

