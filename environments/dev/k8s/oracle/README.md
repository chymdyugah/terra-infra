# Oracle K8s Copy

This folder contains the first Kubernetes copy of the `oracle` service for `dev`.

It mirrors the current ECS shape as closely as possible:

- app image from `chymdy-oracle`
- `SPRING_PROFILES_ACTIVE=dev`
- container port `8080`
- health endpoint `/actuator/health`
- single replica
- ALB-based ingress
- AWS Secrets Manager sync into Kubernetes
- IRSA-ready service account for DB and outbound AWS API access

## Files

- `namespace.yaml`: namespace for Chymdy dev services
- `serviceaccount.yaml`: Oracle service account with IRSA annotation placeholder
- `externalsecret.yaml`: syncs Oracle app secrets from AWS Secrets Manager
- `configmap.yaml`: non-secret Oracle runtime config
- `deployment.yaml`: Oracle workload definition
- `service.yaml`: cluster service for Oracle
- `ingress.yaml`: AWS ALB ingress for direct testing and later route cutover
- `kustomization.yaml`: assemble all Oracle resources

## Before Applying

Replace these placeholders:

- `REPLACE_WITH_ORACLE_IRSA_ROLE_ARN`
- `REPLACE_WITH_ECR_ORACLE_IMAGE`
- `REPLACE_WITH_CLUSTER_SECRET_STORE`
- `REPLACE_WITH_ORACLE_SECRET_NAME`
- `REPLACE_WITH_DEV_ORACLE_HOST`

## Assumptions

- An EKS cluster already exists in `dev`
- AWS Load Balancer Controller is installed
- External Secrets Operator is installed
- A `ClusterSecretStore` or `SecretStore` already exists for AWS Secrets Manager
- The Oracle app can read its DB config and AWS config from environment variables

## Current ECS Reference

- Service name: `chymdy-oracle-service`
- Port: `8080`
- Profile: `dev`
- Health: `/actuator/health`
- Current ALB target group: `oracle-http-tg`

## Rollout Approach

1. Apply this folder to stand up the Kubernetes copy.
2. Validate direct access through the Kubernetes ALB.
3. Compare behavior with the current ECS Oracle service.
4. Update the `dev` API Gateway Oracle route to point to the Kubernetes ALB.
5. Keep ECS Oracle running until the Kubernetes copy is stable.
