# module "ecr_accounts" {
#   source           = "../../modules/ecr"
#   repository_name  = "spg-accounts"
# }

# module "ecr_gateway" {
#   source           = "../../modules/ecr"
#   repository_name  = "chymdy-gatway"
# }

# module "ecr_admin" {
#   source           = "../../modules/ecr"
#   repository_name  = "chymdy-admin"
# }

module "ecr_app_be" {
  source           = "../../modules/ecr"
  providers        = {
    aws = aws.use1
  }
  
  repository_name  = "app-be"
}