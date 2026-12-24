terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
    }
  }
}

resource "aws_amplify_app" "app" {
  name       = var.app_name
  repository = var.repository
  access_token = var.access_token

  # The default build_spec added by the Amplify Console for React.
  build_spec = var.build_spec

  # The default rewrites and redirects added by the Amplify Console.
  custom_rule {
    source = "/<*>"
    status = "404"
    target = "/index.html"
  }
}

resource "aws_amplify_branch" "branches" {
  app_id      = aws_amplify_app.app.id
  for_each    = var.branches

  branch_name = each.key

  framework = "Web"
  stage     = "PRODUCTION"
  enable_auto_build = true

  environment_variables = each.value.env_vars
}

# TODO: Add custom domain and subdomains
# TODO: Figure out how to connect using github app instead of personal access token

