# IAM
# Provision IAM roles need for ECS and other services

module "chymdy-devops-user" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-user"
  version = "6.2.1"

  name                 = "Chymdy-DevOps"
  create_access_key    = false
  create_login_profile = true

  tags = {
    "AKIA4MTWHSW7G6SDNCIY" = "pipelines"
    "AKIA4MTWHSW7O4TGCISQ" = "local"
    "AKIA4MTWHSW7OR7WO6G6" = "github actions and deployment pipelines"
  }

}


module "app-dev-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "AppDevPolicy"

  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": [
            "ecs:Describe*",
            "ecs:List*"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "secretsmanager:GetSecretValue",
            "secretsmanager:DescribeSecret",
            "secretsmanager:ListSecrets"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "amplify:ListApps",
            "amplify:ListBranches",
            "amplify:ListJobs",
            "amplify:GetApp",
            "amplify:GetBranch",
            "amplify:GetJob"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        },
        {
          "Effect": "Allow",
          "Resource": [
            "*"
          ],
          "Action": [
            "sns:*"
          ],
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "sqs:*"
          ],
          "Resource": [
            "*"
          ],
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "secretsmanager:PutSecretValue",
            "secretsmanager:UpdateSecret",
            "secretsmanager:TagResource",
            "secretsmanager:ListSecrets"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-1"
            }
          }
        }
      ]
    }
  EOF

}

module "dev-iam-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "dev-iam-policy"

  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Sid": "AllowViewAccountInfo",
          "Effect": "Allow",
          "Action": [
            "iam:GetAccountPasswordPolicy",
            "iam:ListVirtualMFADevices",
            "iam:ListUsers"
          ],
          "Resource": [
            "arn:aws:iam::*:user/$${aws:username}",
            "arn:aws:iam::*:user/"
          ]
        },
        {
          "Sid": "AllowManageOwnPasswords",
          "Effect": "Allow",
          "Action": [
            "iam:ChangePassword",
            "iam:GetUser",
            "iam:GetLoginProfile",
            "iam:UpdateLoginProfile"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        },
        {
          "Sid": "AllowManageOwnAccessKeys",
          "Effect": "Allow",
          "Action": [
            "iam:CreateAccessKey",
            "iam:DeleteAccessKey",
            "iam:ListAccessKeys",
            "iam:UpdateAccessKey",
            "iam:GetAccessKeyLastUsed"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        },
        {
          "Sid": "AllowManageOwnSigningCertificates",
          "Effect": "Allow",
          "Action": [
            "iam:DeleteSigningCertificate",
            "iam:ListSigningCertificates",
            "iam:UpdateSigningCertificate",
            "iam:UploadSigningCertificate"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        },
        {
          "Sid": "AllowManageOwnSSHPublicKeys",
          "Effect": "Allow",
          "Action": [
            "iam:DeleteSSHPublicKey",
            "iam:GetSSHPublicKey",
            "iam:ListSSHPublicKeys",
            "iam:UpdateSSHPublicKey",
            "iam:UploadSSHPublicKey"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        },
        {
          "Sid": "AllowManageOwnGitCredentials",
          "Effect": "Allow",
          "Action": [
            "iam:CreateServiceSpecificCredential",
            "iam:DeleteServiceSpecificCredential",
            "iam:ListServiceSpecificCredentials",
            "iam:ResetServiceSpecificCredential",
            "iam:UpdateServiceSpecificCredential"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        },
        {
          "Sid": "AllowManageOwnVirtualMFADevice",
          "Effect": "Allow",
          "Action": [
            "iam:CreateVirtualMFADevice",
            "iam:DeleteVirtualMFADevice"
          ],
          "Resource": "arn:aws:iam::*:mfa/*"
        },
        {
          "Sid": "AllowManageOwnUserMFA",
          "Effect": "Allow",
          "Action": [
            "iam:DeactivateMFADevice",
            "iam:EnableMFADevice",
            "iam:ListMFADevices",
            "iam:ResyncMFADevice"
          ],
          "Resource": "arn:aws:iam::*:user/$${aws:username}"
        }
      ]
    }
  EOF

}

module "developer_group" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-group"
  version = "6.2.1"

  name                               = "Developer"
  users                              = []
  enable_self_management_permissions = false

  policies = {
    AmazonS3ReadOnlyAccess       = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
    CloudWatchLogsReadOnlyAccess = "arn:aws:iam::aws:policy/CloudWatchLogsReadOnlyAccess",
    AppDevPolicy                 = module.app-dev-policy.arn
  }
}

module "app-prod-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "AppProdPolicy"

  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Sid": "VisualEditor0",
          "Effect": "Allow",
          "Action": [
            "cloudwatch:GenerateQuery",
            "cloudwatch:GetMetricData",
            "cloudwatch:GetTopologyMap",
            "cloudwatch:ListMetrics",
            "cloudwatch:GetServiceData",
            "cloudwatch:DescribeAnomalyDetectors",
            "cloudwatch:ListServices",
            "cloudwatch:GetService",
            "cloudwatch:DescribeAlarmHistory",
            "cloudwatch:DescribeAlarmsForMetric",
            "cloudwatch:ListDashboards",
            "cloudwatch:ListTagsForResource",
            "cloudwatch:GetMetricWidgetImage",
            "cloudwatch:DescribeInsightRules",
            "cloudwatch:BatchGetServiceLevelIndicatorReport",
            "cloudwatch:BatchGetServiceLevelObjectiveBudgetReport",
            "cloudwatch:GetDashboard",
            "cloudwatch:GetInsightRuleReport",
            "cloudwatch:GetMetricStatistics",
            "cloudwatch:GetTopologyDiscoveryStatus",
            "cloudwatch:ListManagedInsightRules",
            "cloudwatch:ListServiceLevelObjectives",
            "cloudwatch:ListMetricStreams",
            "cloudwatch:GetServiceLevelObjective",
            "cloudwatch:DescribeAlarms",
            "cloudwatch:GetMetricStream"
          ],
          "Resource": "*"
        },
        {
          "Sid": "VisualEditor1",
          "Effect": "Allow",
          "Action": [
            "ecs:ListServicesByNamespace",
            "ecs:GetTaskProtection",
            "ecs:ListAttributes",
            "ecs:ListServiceDeployments",
            "ecs:DescribeTaskSets",
            "ecs:DescribeTaskDefinition",
            "ecs:DescribeClusters",
            "ecs:ListServices",
            "ecs:ListAccountSettings",
            "ecs:DescribeCapacityProviders",
            "ecs:ListTagsForResource",
            "ecs:ListTasks",
            "ecs:ListTaskDefinitionFamilies",
            "ecs:DescribeServiceDeployments",
            "ecs:DescribeServiceRevisions",
            "ecs:DescribeServices",
            "ecs:ListContainerInstances",
            "ecs:DescribeContainerInstances",
            "ecs:DescribeTasks",
            "ecs:ListTaskDefinitions",
            "ecs:ListClusters"
          ],
          "Resource": "*",
          "Condition": {
            "ForAnyValue:StringEquals": {
              "aws:RequestedRegion": "us-east-2"
            }
          }
        },
        {
          "Sid": "VisualEditor2",
          "Effect": "Allow",
          "Action": [
            "logs:ListAnomalies",
            "logs:ListTagsLogGroup",
            "logs:GetDataProtectionPolicy",
            "logs:GetLogRecord",
            "logs:DescribeLogStreams",
            "logs:DescribeSubscriptionFilters",
            "logs:StartQuery",
            "logs:DescribeMetricFilters",
            "logs:GetDeliveryDestination",
            "logs:GetLogDelivery",
            "logs:ListLogDeliveries",
            "logs:StartLiveTail",
            "logs:StopLiveTail",
            "logs:GetLogEvents",
            "logs:FilterLogEvents",
            "logs:DescribeQueryDefinitions",
            "logs:DescribeResourcePolicies",
            "logs:DescribeDestinations",
            "logs:DescribeQueries",
            "logs:GetDelivery",
            "logs:DescribeLogGroups",
            "logs:ListLogGroupsForEntity",
            "logs:ListLogAnomalyDetectors",
            "logs:DescribeAccountPolicies",
            "logs:Unmask",
            "logs:GetDeliveryDestinationPolicy",
            "logs:DescribeDeliverySources",
            "logs:StopQuery",
            "logs:TestMetricFilter",
            "logs:GetLogAnomalyDetector",
            "logs:ListTagsForResource",
            "logs:DescribeDeliveryDestinations",
            "logs:DescribeExportTasks",
            "logs:GetDeliverySource",
            "logs:GetQueryResults",
            "logs:DescribeConfigurationTemplates",
            "logs:DescribeDeliveries",
            "logs:GetLogGroupFields",
            "logs:ListEntitiesForLogGroup"
          ],
          "Resource": "*",
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-2"
            }
          }
        },
        {
          "Effect": "Allow",
          "Resource": [
            "*"
          ],
          "Action": [
            "sns:*"
          ],
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-2"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "sqs:*"
          ],
          "Resource": [
            "*"
          ],
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-2"
            }
          }
        },
        {
          "Effect": "Allow",
          "Action": [
            "secretsmanager:ListSecrets",
            "secretsmanager:DescribeSecret",
            "secretsmanager:GetSecretValue",
            "secretsmanager:PutSecretValue",
            "secretsmanager:UpdateSecret"
          ],
          "Resource": [
            "*"
          ],
          "Condition": {
            "StringEquals": {
              "aws:RequestedRegion": "us-east-2"
            }
          }
        }
      ]
    }
  EOF

}

module "app-s3-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "AppS3Policy"

  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Sid": "VisualEditor0",
          "Effect": "Allow",
          "Action": [
            "s3:PutObject",
            "s3:GetObject",
            "s3:ListBucket",
            "s3:DeleteObject"
          ],
          "Resource": [
            "*"
          ]
        },
        {
          "Sid": "VisualEditor1",
          "Effect": "Allow",
          "Action": "s3:ListAllMyBuckets",
          "Resource": "*"
        }
      ]
    }
  EOF

}

module "mfa-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "MFAPolicy"

  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Sid": "DenyAllWithoutMFA",
          "Effect": "Deny",
          "NotAction": [
            "iam:CreateVirtualMFADevice",
            "iam:EnableMFADevice",
            "iam:ListMFADevices",
            "iam:ResyncMFADevice",
            "iam:DeleteVirtualMFADevice",
            "iam:ListUsers",
            "iam:ListAccountAliases",
            "sts:GetSessionToken",
            "iam:ChangePassword",
            "bedrock:GetInferenceProfile",
            "bedrock:ListInferenceProfiles",
            "bedrock:RenderPrompt",
            "bedrock:GetGuardrail",
            "bedrock:ListGuardrails",
            "bedrock:ApplyGuardrail",
            "bedrock:CallWithBearerToken",
            "bedrock:InvokeModel",
            "bedrock:InvokeModelWithResponseStream"
          ],
          "Resource": "*",
          "Condition": {
            "BoolIfExists": {
              "aws:MultiFactorAuthPresent": "false"
            }
          }
        }
      ]
    }
  EOF
}

module "mfa-group" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-group"
  version = "6.2.1"

  name                               = "MFAGroup"
  enable_self_management_permissions = false
  enable_mfa_enforcement             = false

  users = []

  policies = {
    MFAPolicy = module.mfa-policy.arn
  }
}

module "admin-group" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-group"
  version = "6.2.1"

  name                               = "Admin"
  enable_self_management_permissions = false
  enable_mfa_enforcement             = false

  users = [
    "Chymdy-DevOps",
  ]
  policies = {
    AdministratorAccess = "arn:aws:iam::aws:policy/AdministratorAccess"
  }
}

module "iam-account" {
  source = "terraform-aws-modules/iam/aws//modules/iam-account"

  account_alias = "chymdy-ltd"

  max_password_age               = 90
  minimum_password_length        = 8
  require_uppercase_characters   = true
  require_lowercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  password_reuse_prevention      = 4
  allow_users_to_change_password = true
}

module "lambda-ecs-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name   = "LambdaECSPolicy"
  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": [
            "ecs:UpdateService"
          ],
          "Resource": [
            "arn:aws:ecs:*:${local.account_id}:service/*/*"
          ]
        }
      ]
    }
  EOF
}

module "lambda-sns-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name   = "LambdaSNSPolicy"
  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": [
            "sns:Publish"
          ],
          "Resource": [
            "arn:aws:sns:*:${local.account_id}:*"
          ]
        }
      ]
    }
  EOF
}

module "lambda-ec2-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name   = "LambdaEC2Policy"
  policy = <<-EOF
    {
      "Version": "2012-10-17",
      "Statement": [
        {
          "Effect": "Allow",
          "Action": [
            "ec2:DescribeInstances",
            "ec2:DescribeVolumes",
            "ec2:DescribeVolumesModifications",
            "ssm:DescribeInstanceInformation",
            "ssm:StartAutomationExecution"
          ],
          "Resource": "*"
        },
        {
          "Effect": "Allow",
          "Action": "iam:PassRole",
          "Resource": "${module.signoz-volume-expansion-role.arn}"
        }
      ]
    }
  EOF
}

module "github_oidc_provider" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-oidc-provider"
  version = "6.2.1"

  url = "https://token.actions.githubusercontent.com"

  tags = {
    Name = "Github Actions OIDC Provider"
  }
}

module "github_oidc_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  enable_github_oidc = true

  name = "GithubActionsOIDCRole"

  # Allow workflows from any repository in either organization. GitHub OIDC
  # still prevents repositories outside these organizations from assuming it.
  oidc_wildcard_subjects = [
    "Chymdy/*",
    "repo:Chymdy@162989001/*"
  ]

  # PowerUserAccess covers Terraform-managed AWS services plus direct ECS,
  # ECR, SSM, and S3 operations. IAMFullAccess is required because this stack
  # also manages IAM users, groups, roles, policies, and instance profiles.
  policies = {
    IAMFullAccess   = "arn:aws:iam::aws:policy/IAMFullAccess"
    PowerUserAccess = "arn:aws:iam::aws:policy/PowerUserAccess"
  }
  use_name_prefix = false
}


module "ecsTaskExecutionRole" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  name                    = "ecsTaskExecutionRole"
  create_instance_profile = true
  use_name_prefix         = false
  description             = "Allows EC2 instances to call AWS services on your behalf."

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      principals = [{
        type = "Service"
        identifiers = [
          "ecs-tasks.amazonaws.com",
          "lambda.amazonaws.com",
          "kafkaconnect.amazonaws.com"
        ]
      }]
      actions = [
        "sts:AssumeRole"
      ]
    }
  }

  policies = {
    AmazonECS_FullAccess                                                     = "arn:aws:iam::aws:policy/AmazonECS_FullAccess"
    AmazonECSInfrastructureRolePolicyForServiceConnectTransportLayerSecurity = "arn:aws:iam::aws:policy/service-role/AmazonECSInfrastructureRolePolicyForServiceConnectTransportLayerSecurity"
    AmazonECSInfrastructureRolePolicyForVolumes                              = "arn:aws:iam::aws:policy/service-role/AmazonECSInfrastructureRolePolicyForVolumes"
    AmazonECSTaskExecutionRolePolicy                                         = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
    AmazonSSMFullAccess                                                      = "arn:aws:iam::aws:policy/AmazonSSMFullAccess"
    AppS3Policy                                                              = module.app-s3-policy.arn
    AWSCodeDeployRoleForECS                                                  = "arn:aws:iam::aws:policy/AWSCodeDeployRoleForECS"
    CloudWatchFullAccess                                                     = "arn:aws:iam::aws:policy/CloudWatchFullAccess"
    SecretsManagerReadWrite                                                  = "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  }
}

module "signoz-volume-expansion-policy" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-policy"
  version = "6.2.1"

  name = "signoz-volume-expansion-policy"
  path = "/service-role/"

  policy = <<-EOF
    {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Action": [
                    "ec2:CreateSnapshot",
                    "ec2:CreateTags",
                    "ec2:DeleteSnapshot",
                    "ec2:DescribeVolumes",
                    "ec2:ModifyVolume",
                    "ssm:DescribeInstanceInformation",
                    "ssm:GetCommandInvocation",
                    "ssm:SendCommand"
                ],
                "Resource": "*"
            }
        ]
    }
  EOF

}

module "signoz-volume-expansion-role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  name                    = "signoz-volume-expansion"
  create_instance_profile = false
  use_name_prefix         = false
  description             = "Allows SSM to expand EBS volumes for Signoz."

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      principals = [{
        type = "Service"
        identifiers = [
          "ssm.amazonaws.com"
        ]
      }]
      actions = [
        "sts:AssumeRole"
      ]
    }
  }

  policies = {
    AppS3Policy = module.signoz-volume-expansion-policy.arn
  }
}

module "ecsInstanceRole" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  name                    = "ecsInstanceRole"
  create_instance_profile = true
  use_name_prefix         = false
  description             = "Allows EC2 instances to call AWS services on your behalf."

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      principals = [{
        type = "Service"
        identifiers = [
          "ecs-tasks.amazonaws.com",
          "lambda.amazonaws.com",
          "kafkaconnect.amazonaws.com",
          "ec2.amazonaws.com"
        ]
      }]
      actions = [
        "sts:AssumeRole"
      ]
    }
  }

  policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
    CloudWatchAgentServerPolicy  = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
  }
}

module "testLambda-role-tdismxmm" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role"
  version = "6.2.1"

  name                    = "testLambda-role-tdismxmm"
  create_instance_profile = true
  use_name_prefix         = false
  description             = ""

  trust_policy_permissions = {
    TrustRoleAndServiceToAssume = {
      principals = [{
        type = "Service"
        identifiers = [
          "lambda.amazonaws.com",
        ]
      }]
      actions = [
        "sts:AssumeRole"
      ]
    }
  }

  policies = {}
}

data "aws_iam_role" "ecsInstanceRole" {
  name = "ecsInstanceRole"
}
