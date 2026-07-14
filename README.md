# Max Weather

Infrastructure and deployment tooling for Max Weather, a small weather-forecasting
platform built as a DevOps assignment: Terraform-provisioned AWS infra (EKS, ALB,
Cognito, ECR, Secrets Manager, Route53/ACM), Kubernetes manifests, and a sample
Jenkins pipeline.

One deliberate architecture deviation from a typical "API Gateway" setup: instead
of API Gateway + a Lambda authorizer, auth is handled by the ALB's native Cognito
integration (`authenticate-cognito` listener action) sitting in front of the EKS
workload. That's a browser-redirect/session-cookie auth model rather than a bearer
token one — worth knowing before poking at the API with curl/Postman.

## Repo structure

```
.
├── app/          Go application (see "About the app" below)
├── cicd/         Sample Jenkins pipeline
├── deployment/   Kubernetes manifests
└── terraform/    Infrastructure as code
```

**`app/`** — a small Go HTTP service, plus its `Dockerfile`. Not a monolith, just
one container image. See `app/README.md` for endpoints/config.

**`cicd/Jenkinsfile`** — illustrative pipeline (build → push to ECR → deploy →
smoke test). Not wired up to a running Jenkins instance in this project; it
assumes a Jenkins agent running inside the same EKS cluster with a
ServiceAccount permissioned to push to ECR and update the Deployment.

**`deployment/`** — flat set of Kubernetes manifests, applied with
`kubectl apply -n max-weather -f deployment/`:
`serviceaccount.yaml` (IRSA-annotated), `deployment.yaml`, `service.yaml`,
`ingress.yaml` (ALB + Cognito auth annotations). None of them embed a
`namespace:` field — the namespace is supplied via `-n` on the apply command
instead of being repeated in every file. A few values are environment-specific
placeholders (image tag, ACM cert ARN, Cognito user pool/client IDs) filled in
from `terraform output` — see the comments inline in each file.

## Terraform structure

```
terraform/
├── main.tf, outputs.tf,     Root module: wires everything together.
│   variables.tf, backend.tf This is what you actually `terraform apply`.
├── envs/production/         Just prod.tfvars -- environment-specific config,
│                            kept separate so the root module itself stays
│                            environment-agnostic.
└── modules/                 Reusable, single-purpose modules
```

There's only one environment right now, so the root module lives directly in
`terraform/` rather than behind an `envs/production/` layer of indirection --
`main.tf` wires up every module, `outputs.tf` re-exposes the outputs actually
needed downstream (by the Kubernetes manifests, the pipeline, or by you when
debugging), `variables.tf` declares everything with sane defaults, and
`backend.tf` points at an S3 backend using native S3 locking (`use_lockfile`,
no DynamoDB table). `envs/production/prod.tfvars` overrides the handful of
values that actually differ per environment (instance sizes, NAT toggle,
etc.) — apply with `terraform apply -var-file=envs/production/prod.tfvars`.
If a second environment ever shows up, it gets its own `envs/<name>/*.tfvars`
rather than a full copy of the root module.

Everything under `modules/` follows the same internal shape —
`versions.tf` / `variables.tf` / `main.tf` / `outputs.tf` — and each module
covers exactly one concern:

- **`network`** — VPC, public/private subnets across the AZs, NAT gateway(s),
  route tables.
- **`eks`** — the EKS cluster, its managed node group, the OIDC provider
  (needed for IRSA), and the core add-ons (`vpc-cni`, `coredns`, `kube-proxy`).
- **`iam`** — every IRSA role: the AWS Load Balancer Controller, the
  CloudWatch Observability agent, and the app pod's role (scoped to just the
  one Secrets Manager secret it needs).
- **`ecr`** — the container image repository for the app.
- **`cognito`** — the user pool, Hosted UI domain, and a confidential app
  client (required for the ALB's server-side token exchange). Can also
  provision a disposable demo user for manually testing the login flow.
- **`cloudwatch`** — the app's log group and the
  `amazon-cloudwatch-observability` EKS add-on (Container Insights metrics +
  log shipping), separate from the EKS module's own control-plane log group.
- **`secrets`** — just the Secrets Manager secret *container* for the Google
  API key. Deliberately no `aws_secretsmanager_secret_version` — the actual
  key value is set out-of-band (`aws secretsmanager put-secret-value`) so it
  never touches Terraform state.
- **`dns`** — a DNS-validated ACM certificate for `api.maxweather.site`,
  validated against an existing Route53 hosted zone (not created by this
  module, only referenced).

Rough dependency order: `network` → `eks` → `secrets` → `iam` (needs the
cluster's OIDC provider and the secret's ARN) → `cloudwatch` (needs `eks` and
`iam`), with `dns`, `ecr`, and `cognito` free-standing. Terraform resolves
this automatically from the module input/output references in `main.tf`; the
order above is just for reading the code, not something you need to enforce
by hand.

One thing Terraform deliberately does *not* manage: the ALB itself. It's
created dynamically by the AWS Load Balancer Controller from the `Ingress`
resource in `deployment/`, not by a Terraform resource — so its DNS name
isn't known until after `kubectl apply`, and the final Route53 record
pointing `api.maxweather.site` at it is a manual step.

## About the app

A backend application wasn't actually required by this assignment — the brief
was about the infrastructure and deployment pipeline, not the workload running
on top of it. I built a small Go app anyway with the help of Claude Code,
since a pipeline that builds,pushes, and deploys "nothing in particular" doesn't 
demonstrate as much as one moving a real container through it. It's a thin wrapper
around Google's Geocoding API: given a place name/address, it resolves lat/lng, 
which is the piece a weather platform like this would need before it can look up a
forecast for that location. It also gave the IAM/Secrets Manager/IRSA and
ALB/Cognito pieces something real to authenticate and authorize, rather than
those being untested Terraform code with nothing exercising them.

## Demo

To make a demo of this application, I purchased a cheap domain
(`maxweather.site`, from GoDaddy) and created a Route53 hosted zone for it in
my trial AWS account.

I deployed a demo environment via the Terraform code in this repo and
deployed the app to it, exposed at `https://api.maxweather.site`, wired with
Cognito for user authentication (the ALB's native `authenticate-cognito`
action described above).

