# terra-infra

Infrastructure as code for the Chymdy platform on AWS. Terraform provisions the
cloud resources, and a set of Kubernetes manifests supports an ongoing
migration off ECS.

## Repository layout

```
.
├── environments/
│   └── dev/                  # Terraform root module for the dev environment
│       ├── *.tf              # One file per service area (network, ecs, rds, s3, iam, ...)
│       ├── k8s/              # Kubernetes manifests (ECS → K8s migration)
│       ├── lambda-functions/ # Python source for Lambda functions
│       └── scripts/          # Operational helper scripts (RDS access, runner cleanup)
├── modules/                  # Reusable Terraform modules
├── K8S_MIGRATION_TODO.md     # Migration plan and backlog
├── requirements.txt          # Python dependencies for the helper scripts
└── renovate.json             # Dependency update config
```

### What the dev stack manages

The files in `environments/dev` are split by AWS service:

| Area | Files |
| --- | --- |
| Networking | `network.tf` (VPC via `terraform-aws-modules/vpc`), `route53.tf`, `acm.tf` |
| Compute | `ecs.tf`, `ecr.tf`, `ec2-instance.tf`, `lambda.tf` |
| Data | `rds.tf`, `elasticache.tf` (Valkey), `s3.tf` |
| Edge | `alb.tf`, `apigateway.tf`, `cloudfront.tf`, `waf.tf` |
| Messaging and events | `sns.tf`, `sqs.tf`, `event-bridge.tf` |
| Security and access | `iam.tf` (incl. GitHub OIDC role, MFA policy), `ssm.tf` |
| Monitoring | `cloudwatch.tf` |
| Existing resources | `imports.tf` (`import` blocks for resources created outside Terraform) |

### Modules

`modules/` holds the in-house modules the environments call: `acm`, `amplify`,
`api-gateway`, `cloudfront-functions`, `cloudwatch`, `dynamodb`, `ec2-instance`,
`ecr`, `ecs`, `elasticache`, `elasticache-infra`, `iam-infra`, `network`, `rds`,
`rds-infra`, `s3`, `service-secret`, `sg`, `sns`, `sqs`, `ssm`, `tunnels`,
`vpc-peering`, `waf` and `wafv2`.

`modules/terraform-aws-ecs-6.8.0` is a vendored copy of the upstream
`terraform-aws-modules/ecs` module, version 6.8.0. Don't edit it in place;
upgrade it by replacing the folder with a newer release.

Some stacks also pull modules straight from the Terraform Registry
(`terraform-aws-modules/vpc`, `terraform-aws-modules/rds`, and others).

## Prerequisites

- Terraform >= 1.5.6 (AWS provider `~> 6.44.0`)
- AWS credentials for the target account, via a profile or environment variables
- Python 3 for the helper scripts
- AWS Session Manager plugin, for SSM-based access to instances
- `kubectl` and `kustomize`, for the Kubernetes manifests

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Working with Terraform

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

Things to know:

- **State is local.** `providers.tf` uses the `local` backend, so state lives in
  `environments/dev/terraform.tfstate`. That file is git-ignored. Keep it backed
  up, and don't run applies from two machines at once.
- **Region.** Dev runs in `us-east-1`. Modules pass the aliased provider
  `aws.use1` explicitly. The unaliased default provider sets no region, so also
  set `AWS_REGION=us-east-1` (or use a profile that does) for anything that
  falls back to it.
- **Variables.** `terraform.tfvars` holds environment values and is git-ignored.
  Get a copy from a teammate or recreate it from `variables.tf`.
- **Lambda builds.** Lambda packages are built into `builds/`, which is
  git-ignored and regenerated on `plan`/`apply`.


## Lambda functions

Source in `environments/dev/lambda-functions`, wired up in `lambda.tf`:

- `extend-signoz-volume.py` grows the SigNoz root EBS volume and filesystem
  when a CloudWatch disk alarm fires (via EventBridge and the
  `AWS-ExtendEbsVolume` SSM runbook).
- `delete.py` reacts to delete events captured by EventBridge.

## Conventions

- Never commit secrets, state files or `.tfvars`. `.gitignore` covers the
  common cases, and application secrets live in AWS Secrets Manager.
- Run `terraform fmt -recursive` before committing.
- Renovate opens pull requests for dependency updates.
