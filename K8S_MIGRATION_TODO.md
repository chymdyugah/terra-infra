# Kubernetes Migration TODO

Migration strategy:

- Start in `dev`, not `prod`.
- Build a Kubernetes copy of the existing ECS-based `dev` environment.
- Keep ECS and Kubernetes running in parallel during migration.
- Only drop ECS components after the Kubernetes copy is stable and validated.

This backlog is based on the current layout and will be implemented in `dev` first using:

- `environments/dev`

Reference production files can still be used to understand the service shape and dependencies:

- `environments/prod/ecs.tf`
- `environments/prod/hyperrail-ecs.tf`
- `environments/prod/apigateway.tf`
- `environments/prod/hyperrail-apigateway.tf`
- `environments/prod/rds.tf`
- `environments/prod/elasticache.tf`

## Phase 0: Scope And Inventory

- [ ] Create a complete service inventory for current ECS workloads:
  - Chymdy: `gateway`, `accounts`, `exchange`, `onchain`, `oracle`, `admin`, `ledger`, `notification`
  - Hyperrail: `user`, `admin`, `chat`
- [ ] For each service, capture:
  - container image and tag strategy
  - CPU and memory
  - port mappings
  - health check endpoints
  - environment variables
  - Secrets Manager dependencies
  - RDS dependencies
  - Redis dependencies
  - SNS/SQS dependencies
  - public vs internal exposure
- [ ] Identify all ALBs/NLBs currently used by each service.
- [ ] Identify all API Gateway routes currently pointing at ECS-backed load balancers.
- [ ] Identify which security groups currently allow app-to-RDS and app-to-Redis access.
- [ ] Mark services that are safe for pilot migration and services that must be moved late.

## Phase 1: Target Architecture Decisions

- [ ] Confirm AWS EKS as the target platform.
- [ ] Confirm that `dev` is the first migration environment.
- [ ] Confirm the cutover model:
  - Kubernetes is created as a copy of ECS in `dev`
  - ECS remains active during validation
  - ECS is removed only after the Kubernetes copy is stable
- [ ] Keep the following outside Kubernetes for phase 1:
  - API Gateway
  - WAF
  - Route53
  - RDS
  - ElastiCache/Redis
  - SNS/SQS
  - Secrets Manager
- [ ] Decide namespace split:
  - `chymdy`
  - `hyperrail`
  - `platform`
- [ ] Decide ingress model for phase 1:
  - preserve per-service load balancers temporarily, or
  - consolidate to shared ALBs where practical
- [ ] Decide deployment model:
  - GitOps, or
  - Terraform + Helm + raw manifests
- [ ] Define rollback policy for each service cutover.

## Phase 2: EKS Foundation

- [ ] Create Terraform for a `dev` EKS cluster in the existing VPC and subnets.
- [ ] Create managed node groups or Karpenter-backed capacity.
- [ ] Define cluster security groups and node security groups.
- [ ] Install and configure:
  - metrics-server
  - AWS Load Balancer Controller
  - EBS CSI driver
  - ExternalDNS if needed
  - cluster autoscaling component
- [ ] Create base namespaces, quotas, and default network policies.
- [ ] Add CloudWatch and/or OpenTelemetry cluster-level observability.
- [ ] Define Kubernetes logging and trace export standards.

## Phase 3: IAM And Secrets

- [ ] Replace shared ECS task-role assumptions with IRSA.
- [ ] Create service accounts and IAM roles for:
  - application pods
  - ingress controller
  - external secrets controller
  - telemetry components
- [ ] Install and configure External Secrets or Secrets Store CSI.
- [ ] Map each ECS secret set to Kubernetes secret definitions without changing key names unless necessary.
- [ ] Remove direct dependency on broad shared task roles where possible.

## Phase 4: Networking And Access

- [ ] Define ingress patterns for Chymdy services.
- [ ] Define ingress patterns for Hyperrail services.
- [ ] Create internal vs public exposure rules for each service.
- [ ] Update RDS security groups to allow EKS node/pod access.
- [ ] Update Redis security groups to allow EKS node/pod access.
- [ ] Review and tighten permissive rules currently using `0.0.0.0/0`, especially around database and Redis access.
- [ ] Define service-to-service communication rules for Kubernetes.

## Phase 5: Observability Migration

- [ ] Replace ECS per-task `signoz-collector` sidecar pattern with a Kubernetes-native design.
- [ ] Decide where sidecars are still required and where a shared collector is enough.
- [ ] Preserve trace, metric, and log naming so dashboards and alerts do not break.
- [ ] Confirm readiness, liveness, and startup probe standards for all services.

## Phase 6: Kubernetes Service Templates

- [ ] Create reusable deployment templates for Java services including:
  - `Deployment`
  - `Service`
  - `Ingress` or TargetGroupBinding
  - `HorizontalPodAutoscaler`
  - `PodDisruptionBudget`
  - `ServiceAccount`
  - `ConfigMap`
  - `Secret`
- [ ] Standardize resource requests and limits from current ECS CPU/memory settings.
- [ ] Standardize health probes from existing actuator or service-specific endpoints.
- [ ] Standardize graceful shutdown and rollout settings.

## Phase 7: Pilot Migration

- [ ] Pick one lower-risk service for the first end-to-end copy in `dev`.
- [ ] Recommended first candidates:
  - `notification`
  - `admin`
- [ ] Deploy the pilot service to EKS with the same image and configuration as ECS.
- [ ] Expose it through the chosen ingress model.
- [ ] Smoke test it directly through the Kubernetes-backed load balancer.
- [ ] Run the ECS and Kubernetes versions in parallel in `dev`.
- [ ] Validate that the Kubernetes copy behaves the same as the ECS service.
- [ ] Cut one `dev` API Gateway or LB integration over to the Kubernetes-backed target.
- [ ] Keep the ECS service running for rollback until stability is proven.
- [ ] Define and verify rollback steps before production traffic is increased.

## Phase 8: Core Service Migration Waves

### Wave 1

- [ ] Copy `notification` to Kubernetes in `dev`
- [ ] Copy `oracle` to Kubernetes in `dev`
- [ ] Copy Hyperrail `chat` to Kubernetes in `dev`

### Wave 2

- [ ] Copy `exchange` to Kubernetes in `dev`
- [ ] Copy `ledger` to Kubernetes in `dev`
- [ ] Copy `onchain` to Kubernetes in `dev`

### Wave 3

- [ ] Copy Hyperrail `admin` to Kubernetes in `dev`
- [ ] Copy `accounts` to Kubernetes in `dev`
- [ ] Copy Hyperrail `user` to Kubernetes in `dev`

### Final Wave

- [ ] Copy `gateway` to Kubernetes in `dev`

## Phase 9: Edge And Routing Cutover

- [ ] For each copied service in `dev`, switch API Gateway integration or LB target from ECS to Kubernetes.
- [ ] Validate:
  - health checks
  - latency
  - error rate
  - connection pool behavior
  - queue consumers and publishers
  - DB pressure
  - Redis pressure
- [ ] Keep old ECS services available until at least one stable release cycle has passed.
- [ ] Move the `gateway` service last because it is the highest-risk public edge component.
- [ ] After `dev` stability is proven, repeat the same copy-first migration model in `prod`.
- [ ] Re-evaluate whether the current API Gateway -> NLB -> ALB chain should be simplified after compute migration is complete.

## Phase 10: Cleanup

- [ ] Remove old ECS services after cutover stabilization.
- [ ] Remove unused task definitions.
- [ ] Remove unused ALBs/NLBs.
- [ ] Remove unused ECS-specific security groups.
- [ ] Remove obsolete Secrets Manager entries created only for ECS runtime usage.
- [ ] Remove ECS-specific Terraform modules once no production traffic depends on them.

## Immediate Next Tasks For This Repo

- [ ] Add new Terraform files for EKS foundation in `environments/dev`.
- [ ] Define the initial platform add-ons needed for EKS.
- [ ] Create a service migration worksheet for each ECS service in `dev`.
- [ ] Pick the pilot service and document its current dependencies from Terraform.
- [ ] Implement the first Kubernetes deployment manifests or Helm chart for the pilot service.
- [ ] Keep the existing ECS `dev` components untouched until the Kubernetes copy is proven stable.
