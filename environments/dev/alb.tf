module "be_alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "10.0.2"
  providers = {
    aws = aws.use1
  }

  create_security_group            = false
  drop_invalid_header_fields       = false
  enable_cross_zone_load_balancing = true
  enable_deletion_protection       = false
  enable_http2                     = false
  idle_timeout                     = 3600
  ip_address_type                  = "ipv4"
  listeners = {
    "80" = {
      weighted_forward = {
        target_groups = [
          {
            target_group_key = "be-alb-tg"
            weight           = 1
          }
        ]
        stickiness = {
          duration = 3600
          enabled  = false
        }
      }
      port     = 80
      protocol = "HTTP"
    }
    "443" = {
      weighted_forward = {
        target_groups = [
          {
            target_group_key = "be-alb-tg"
            weight           = 1
          }
        ]
        stickiness = {
          duration = 3600
          enabled  = false
        }
      }

      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
      certificate_arn = module.api_chymdy_com.certificate_arn
    }
  }
  load_balancer_type = "application"
  name               = "chymdy-notification-alb"
  security_groups    = [module.chymdy-webflow-sg.security_group_id]
  subnets            = module.dev-network.public_subnets
  target_groups = {
    "be-alb-tg" = {
      create_attachment = false
      health_check = {
        enabled             = true
        healthy_threshold   = 5
        interval            = 30
        path                = "/actuator/health"
        protocol            = "HTTP"
        timeout             = 5
        unhealthy_threshold = 2
      }
      ip_address_type = "ipv4"
      name            = "be-alb-tg"
      port            = 80
      protocol        = "HTTP"
      target_type     = "ip"
    }
  }
  vpc_id = module.dev-network.vpc_id
}

