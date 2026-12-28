# AWS Retail Store — Enterprise Cloud-Native Platform

![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A51.5-7B42BC?logo=terraform&logoColor=white)
![AWS EKS](https://img.shields.io/badge/AWS-EKS%20v1.37-FF9900?logo=amazonaws&logoColor=white)
![Istio](https://img.shields.io/badge/Istio-v1.32-466BB0?logo=istio&logoColor=white)
![Argo CD](https://img.shields.io/badge/Argo%20CD-GitOps-EF7B4D?logo=argo&logoColor=white)
![Argo Rollouts](https://img.shields.io/badge/Argo%20Rollouts-Canary-EF7B4D?logo=argo&logoColor=white)
![Grafana](https://img.shields.io/badge/Grafana-Prometheus-F46800?logo=grafana&logoColor=white)
![WAFv2](https://img.shields.io/badge/AWS-WAFv2-DD344C?logo=amazonaws&logoColor=white)
![Checkov](https://img.shields.io/badge/Checkov-IaC%20Scan-2B90D9)
![SonarCloud](https://img.shields.io/badge/SonarCloud-SAST-F3702A?logo=sonarcloud&logoColor=white)
![Trivy](https://img.shields.io/badge/Trivy-Image%20Scan-1904DA?logo=aquasecurity&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-CI%2FCD-2088FF?logo=githubactions&logoColor=white)

An end-to-end AWS DevOps and Cloud-Native platform deploying the [AWS Retail Store Sample App](https://github.com/aws-containers/retail-store-sample-app) across three decoupled repositories with modular Terraform IaC, Shift-Left security scanning, GitOps continuous delivery, Istio service mesh, progressive Canary rollouts, event-driven Serverless analytics, and Prometheus/Grafana observability.

> This repository (`retail-store-infra`) is the **main architecture hub** of the project.

![Live Retail Store UI](./docs/screenshots/01-store-ui.png)

---

## Multi-Repository Ecosystem

| Repository | Responsibility | Key Technologies |
| :--- | :--- | :--- |
| **[retail-store-infra](https://github.com/mataz96/retail-store-infra)** *(this repo)* | Cloud infrastructure, remote state, security policies, and IaC CI | Terraform (7 modules + bootstrap), AWS EKS, VPC, RDS, DynamoDB, Lambda, ECR, WAFv2, Checkov |
| **[retail-store-app](https://github.com/mataz96/retail-store-app)** | Polyglot microservices, Lambda handler, hardened Dockerfiles, and App CI | Java 21, Go 1.25, Node.js 20, Python 3.12, SonarCloud, Trivy, GitHub Actions, Amazon ECR |
| **[retail-store-gitops](https://github.com/mataz96/retail-store-gitops)** | Kubernetes manifests, Helm chart, GitOps sync, and Canary delivery | Helm v2, Argo CD, Argo Rollouts, Istio VirtualService/Gateway, External Secrets v1, ALB Ingress |

---

## Architecture

```mermaid
flowchart LR
    User["Users / Internet"] --> ALB["AWS ALB + WAFv2\n(OWASP, SQLi, Rate Limit)"]
    ALB --> GW["Istio IngressGateway\n(istio-system, NodePort)"]

    subgraph EKS["Amazon EKS v1.37 (2 x m7i-flex.large, us-east-1a/1b)"]
        direction TB
        GW --> VS["VirtualService\n(ui-stable / ui-canary)"]

        subgraph NS["Namespaces: retail-dev & retail-prod (Istio native sidecar)"]
            UI["ui (Java 21)\nArgo Rollout Canary"]
            CAT["catalog (Go 1.25)"]
            CHK["checkout (Node.js 20)"]
            CART["cart (Java 21)\nIRSA: cart-sa"]
            ORD["orders (Java 21)"]
            UI --> CAT
            UI --> CART
            UI --> CHK
            UI --> ORD
            CHK --> ORD
        end

        VS --> UI

        ARGO["Argo CD"] -.->|"GitOps sync"| NS
        ARO["Argo Rollouts"] -.->|"Weight shift"| VS
        ESO["External Secrets v1\n(IRSA)"] -.->|"Sync DB creds"| ORD
        PROM["Prometheus"] -.->|"Scrape Envoy metrics"| NS
        GRAF["Grafana"] --> PROM
    end

    ORD --> RDS["Amazon RDS PostgreSQL 16\n(Private DB Subnets, gp3 encrypted)"]
    SM["AWS Secrets Manager"] -.-> ESO
    CART --> DDB["Amazon DynamoDB\n(PAY_PER_REQUEST + GSI)"]
    DDB -->|"Streams (NEW_AND_OLD_IMAGES)"| LMB["AWS Lambda\n(Python 3.12)"]
    LMB --> CW["CloudWatch Logs\n(7-day retention)"]

    GH["GitHub Actions\n(SonarCloud + Trivy + Checkov)"] --> ECR["Amazon ECR\n(5 microservice repos)"]
    ECR -.->|"Pull images"| NS
    TF["Terraform Remote State\nS3 (AES256 + Versioning) + DynamoDB Lock"] -.-> EKS
```

---

## Repository Structure

```text
retail-store-infra/
├── .github/workflows/
│   └── terraform-ci.yml      # terraform fmt, validate (dev + prod), Checkov scan + artifact
├── bootstrap/
│   └── main.tf               # S3 tfstate bucket (AES256, versioned, private) + DynamoDB lock table
├── modules/
│   ├── vpc/                  # VPC, IGW, 2 public + 2 private DB subnets, RDS subnet group
│   ├── security/             # Cluster, Worker Node, and RDS Security Groups (least-privilege port 5432)
│   ├── ecr/                  # 5 ECR repositories (ui, catalog, checkout, cart, orders)
│   ├── rds/                  # Encrypted PostgreSQL 16 + random_password + Secrets Manager secret
│   ├── serverless/           # DynamoDB table + GSI + Streams + IAM + Python 3.12 Lambda + CloudWatch
│   ├── eks/                  # EKS cluster, OIDC provider, managed node group, 3 IRSA roles
│   └── waf/                  # Regional WAFv2 Web ACL (Common, SQLi, IP rate limit)
├── environments/
│   ├── dev/                  # 10.10.0.0/16, EKS 1.37, 2 x m7i-flex.large, state key dev/terraform.tfstate
│   └── prod/                 # 10.20.0.0/16, EKS 1.37, m7i-flex.large, state key prod/terraform.tfstate
└── docs/screenshots/         # Verified live deployment screenshots
```

---

## Live Verification & Screenshots

### 1. Edge Security — AWS WAFv2 Blocking SQL Injection
Normal store traffic returns `HTTP 200`, while a SQL injection payload (`?id=1' OR '1'='1`) is blocked at the ALB edge with `HTTP 403 Forbidden` by `AWSManagedRulesSQLiRuleSet`.

| Terminal Check (`200` vs `403`) | Browser Response (`403 Forbidden`) |
| :---: | :---: |
| ![WAF Terminal Proof](./docs/screenshots/02-waf-block.png) | ![WAF Browser 403](./docs/screenshots/03-waf-block.png) |

### 2. Event-Driven Serverless Analytics (DynamoDB Streams → Lambda → CloudWatch)
Cart operations (`INSERT`, `MODIFY`, `REMOVE`) stream asynchronously from DynamoDB (`NEW_AND_OLD_IMAGES`) into a Python 3.12 Lambda function (`/aws/lambda/retail-store-dev-cart-analytics`) executing in single-digit milliseconds at ~33 MB RAM.

![Lambda Cart Analytics Logs](./docs/screenshots/04-lambda-logs.png)

### 3. Cluster Health, Native Sidecars & External Secrets Sync
Both `m7i-flex.large` nodes span `us-east-1a` and `us-east-1b`. All 10 microservice pods across `retail-dev` and `retail-prod` report `2/2 Running` with `0` restarts (app container + Istio 1.32 native sidecar), and both `ExternalSecret` objects show `SecretSynced / True` from AWS Secrets Manager.

![EKS Nodes, Pods, and ExternalSecrets](./docs/screenshots/07-eks-pods-secrets.png)

### 4. GitOps Continuous Delivery (Argo CD)
Both `retail-store-dev` and `retail-store-prod` are managed declaratively from [`retail-store-gitops`](https://github.com/mataz96/retail-store-gitops) with automated pruning and self-healing enabled.

![Argo CD Healthy and Synced Applications](./docs/screenshots/05-argocd-apps.png)

### 5. Progressive Canary Rollouts Observed in Grafana
Traffic weight shifting during two live `ui` Canary rollouts (`20% → pause → 50% → 30s → 100%`) measured via Prometheus `reporter="source"` metrics so `ui-stable` and `ui-canary` percentages sum accurately to 100%.

![Grafana Canary Traffic Split](./docs/screenshots/06-grafana-canary.png)

### 6. CI/CD Pipelines & Shift-Left Security Scans
- **Application CI (`retail-store-app`):** SonarCloud SAST, smart path-filtered Docker builds, Trivy `HIGH/CRITICAL` image scans, and automated Amazon ECR pushes.
- **Infrastructure CI (`retail-store-infra`):** `terraform fmt -check`, `terraform validate` across `dev` and `prod`, and Checkov IaC scanning (`146 passed / 61 documented demo/cost exceptions`, uploaded as `checkov-security-report`).

| App CI (SonarCloud + Build + Trivy) | Infra CI (Validate + Checkov) |
| :---: | :---: |
| ![GitHub Actions App CI](./docs/screenshots/08-github-actions-app.png) | ![GitHub Actions Terraform Checkov](./docs/screenshots/08-github-actions-checkov.png) |

---

## Security & Cost Controls

- **Edge Protection:** Regional AWS WAFv2 Web ACL with `AWSManagedRulesCommonRuleSet`, `AWSManagedRulesSQLiRuleSet`, and IP-based `RateLimitRule` (`1000` req/5m).
- **Network Isolation:** RDS PostgreSQL 16 runs in private DB subnets (`publicly_accessible = false`, `storage_encrypted = true`), accepting port `5432` strictly from the worker-node Security Group.
- **Zero Static AWS Keys in Pods:** Three dedicated IRSA roles in `modules/eks/irsa.tf` scope access for `aws-load-balancer-controller`, `external-secrets` (single RDS secret ARN), and `cart-sa` (single DynamoDB table + `/index/*`).
- **Encrypted Remote State:** Terraform state uses S3 server-side encryption (`AES256`), versioning, full public-access blocking, and DynamoDB locking.
- **Hardened Containers:** Multi-stage builds across Java 21 (`eclipse-temurin:21-jre-alpine`), Go 1.25 (`alpine:3.21`), and Node.js 20 (`node:20-alpine`), all running as non-root users (`appuser` / `node`).
- **Shift-Left & Cost Hygiene:** Checkov, SonarCloud, and Trivy run in GitHub Actions; demo environments use `PAY_PER_REQUEST` DynamoDB, 7-day CloudWatch log retention, single-AZ RDS, and reproducible full teardown.

---

## Engineering Decisions & Real-World Troubleshooting

| Challenge Encountered | Root Cause | Solution Implemented |
| :--- | :--- | :--- |
| **`t3.medium` & EKS `1.30` rejected** | Free Tier EC2 restriction rejected `t3.medium`; EKS `1.30` reached end of support in the region. | Switched to `m7i-flex.large` (2 vCPU, 8 GB RAM) and `cluster_version = "1.37"` in `environments/*/terraform.tfvars`. |
| **ALB stuck with `HTTP 503`** | Both the EKS auto-created cluster SG and custom `node-sg` carried `kubernetes.io/cluster/<name>`, causing `expected exactly one securityGroup`. | Removed the duplicate `kubernetes.io/cluster/${var.cluster_name}` tag from `aws_security_group.node` in `modules/security/main.tf`. |
| **Istio Helm repo `403 Forbidden`** | Legacy GCS chart repo `istio-release.storage.googleapis.com` was deprecated. | Switched to the official `https://blob.istio.io/istio-release/charts` repository (Istio `v1.32.2`). |
| **External Secrets CRD & webhook error** | Latest External Secrets Operator removed `v1beta1` and raced webhook endpoints right after Helm install. | Upgraded `ClusterSecretStore` and `ExternalSecret` to `external-secrets.io/v1` and waited for webhook rollout readiness. |
| **Kiali showed `50% / 50%` after Canary finished** | When `ui-stable` and `ui-canary` select the same single pod, `istio-ingressgateway` (`reporter="source"`) logs 100% to `ui-stable`, while inbound Envoy (`reporter="destination"`) maps alphabetically to `ui-canary`. Kiali merges both. | Replaced Kiali with **Grafana** and filtered PromQL strictly by `reporter="source"`. |
| **Istio `1.32` pods counted as `1/1` in custom scripts** | Native Kubernetes sidecars place `istio-proxy` inside `initContainerStatuses` (`restartPolicy: Always`) rather than `containerStatuses`. | Included native sidecar init containers when computing readiness counts (`2/2`). |
| **Orders service DB connection env vars** | Spring Boot config uses `retail.orders.persistence` (no `.postgres.`) and `name` (not `dbname`). | Mapped `RETAIL_ORDERS_PERSISTENCE_{ENDPOINT,NAME,USERNAME,PASSWORD}` in `orders.yaml`. |
| **Checkov artifact upload empty** | `checkov-action@v12` exports CLI output inside `$CHECKOV_RESULTS`. | Wrote `printf '%s\n' "$CHECKOV_RESULTS" > checkov-report.txt` before `actions/upload-artifact@v4`. |

---

## Quickstart & Safe Teardown

### 1. Bootstrap Remote State (one-time)
```bash
cd bootstrap
terraform init
terraform apply
```

### 2. Provision Dev Infrastructure
```bash
cd ../environments/dev
terraform init
terraform plan
terraform apply
aws eks update-kubeconfig --region us-east-1 --name retail-store-dev
```

### 3. Install Cluster Add-ons & Sync GitOps
Install `aws-load-balancer-controller`, `external-secrets` (`v1`), Istio (`v1.32.2` from `https://blob.istio.io/istio-release/charts`), Prometheus, Grafana, Argo CD, and Argo Rollouts, then apply `argocd/app-dev.yaml` and `argocd/app-prod.yaml` from [`retail-store-gitops`](https://github.com/mataz96/retail-store-gitops).

### 4. Clean Teardown (Back to `$0.00`)
Always delete Argo CD applications and the ALB Ingress **before** `terraform destroy` so the AWS Load Balancer Controller removes the ALB and ENIs cleanly:

```bash
kubectl delete application retail-store-dev retail-store-prod -n argocd
kubectl delete ingress retail-store-alb -n istio-system --ignore-not-found
aws elbv2 describe-load-balancers --region us-east-1 --query 'LoadBalancers[].LoadBalancerName'

cd environments/dev
terraform destroy -auto-approve
```

---

## Attribution

Application microservices are adapted from the official [AWS Containers Retail Store Sample App](https://github.com/aws-containers/retail-store-sample-app) for educational and portfolio demonstration purposes.
