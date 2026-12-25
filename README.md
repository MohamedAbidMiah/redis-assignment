# Cloud-Native FastAPI & Redis Platform on AWS EKS

End-to-end cloud-native platform provisioning **AWS EKS** with **Terraform**, deploying a **FastAPI + Redis** service via **Helm** and **ArgoCD GitOps**, secured with **Trivy** scanning and **Istio** strict mTLS, and instrumented with **Prometheus** metrics.

## Architecture & Highlights

- **Infrastructure as Code (Terraform, `eu-west-2`):**
  - S3 remote state bootstrap (`infra/terraform/bootstrap/`)
  - Modular VPC with public/private subnets & optional NAT gateway (`infra/terraform/vpc/`)
  - AWS EKS cluster with API authentication mode, AL2023 managed node group, OIDC/IRSA, ECR repository, ALB Controller IAM policy, EBS CSI (`gp3`), and core addons (`vpc-cni`, `kube-proxy`, `coredns`) (`infra/terraform/eks/`)
- **Containerised Application (`app.py` & `Dockerfile`):**
  - FastAPI service backed by Redis with `/health` and `/ready` probes
  - Prometheus metrics exposed via `prometheus-fastapi-instrumentator`
  - Multi-stage hardened `Dockerfile` running `pytest` during build, stripping `setuptools`/`wheel`, and executing as non-root user (`uid 10000`)
- **Dual CI/CD Pipelines:**
  - **GitHub Actions (`.github/workflows/ci.yaml`):** Spins up an ephemeral `kind` cluster, builds & loads the image, runs `helm lint`, deploys the Helm chart, and runs live HTTP smoke tests (`/`, `POST /cache`, `GET /cache`)
  - **Jenkins (`Jenkinsfile`):** Builds `linux/amd64` image, scans with **Trivy** (fails on fixable `HIGH`/`CRITICAL` CVEs), pushes to AWS ECR, and updates image tags in the separate GitOps repository ([`redis-assignment-gitops`](https://github.com/MohamedAbidMiah/redis-assignment-gitops))
- **GitOps & Service Mesh:**
  - Helm chart under `helm/redis-app/` with `dev`/`prod` overrides
  - ArgoCD application manifest (`argocd/application.yaml`) with automated prune & self-heal
  - Istio `Gateway`, `VirtualService`, and `PeerAuthentication` configured for `STRICT` mTLS (`istio/`)

## Local Setup & Placeholders

Before deploying to your own AWS account or cluster:
1. Copy `infra/terraform/eks/terraform.tfvars.example` to `infra/terraform/eks/terraform.tfvars` and set your AWS account ID, state bucket, admin IAM principal ARN, and allowed CIDR.
2. Copy `k8s/redis-secret.yaml.example` to `k8s/redis-secret.yaml` and replace the placeholder password.
3. Replace `123456789012` in `Jenkinsfile` and `helm/redis-app/values-eks.yaml` with your AWS account ID (or pass via CI credentials/overrides).

> **Note:** Real `*.tfvars` files, `k8s/redis-secret.yaml`, and local binaries are intentionally excluded via `.gitignore`. Placeholder values (`123456789012` and RFC 5737 `203.0.113.10/32`) are used in committed examples.