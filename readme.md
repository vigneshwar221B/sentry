**Project**: 

This repo contains Terraform code and templates to deploy Sentry on Amazon EKS and wire it up with common AWS services (RDS, ElastiCache, MSK, S3, EBS, IAM, Ingress, cert-manager, and related infra).

**Quick Summary**

- **Purpose:** Deploy a production-ready Sentry instance into an AWS EKS cluster using Terraform and Helm values included in this repo.
- **Key AWS services used:** `EKS`, `RDS` (Postgres), `ElastiCache` (Redis), `MSK` (Kafka), `S3` (object storage), `EBS` (block storage), `IAM`, `SSM` (for secure parameters), `Ingress-NGINX`, `cert-manager`.
- **Where to customize:** `templates/helm-sentry-values.yaml` and the `terraform.tfvars` / `terraform.sample.tfvars` files.

**Prerequisites**

- **Local tools:** Install and configure `terraform` (>= 1.0 recommended), `kubectl`, `aws` CLI, and `helm` (>=3).
- **AWS credentials:** Configure AWS credentials locally (e.g. `aws configure`) and ensure you have permissions to create EKS, RDS, MSK, IAM, S3 and related resources.
- **Kubernetes access:** `kubectl` configured to talk to the EKS cluster that Terraform will create or manage.

**Files of interest**

- `terraform.tfvars` / `terraform.sample.tfvars`: main variables for customizing the deployment.
- `sentry.tf`: Terraform module/file that holds Sentry-specific resources or Helm release definitions.
- `eks.tf`, `rds.tf`, `elasticache.tf`, `msk.tf`, `s3.tf`, `storage.ebs.tf`, `ingress-nginx.tf`, `cert-manager.tf`: infrastructure for AWS services.
- `ssm.tf`: where secrets or parameters might be stored/managed in SSM Parameter Store.
- `templates/helm-sentry-values.yaml`: Helm values used to configure the Sentry Helm chart. Edit this to change Sentry configuration, persistence, image tags, etc.
- `templates/aws-ebs-csi-driver-iam-role.json` and `templates/aws-ebs-csi-driver-iam-policy.json`: IAM artifacts for EBS CSI driver.

Getting started

- Copy the sample variables and edit for your environment:

```bash
cp terraform.sample.tfvars terraform.tfvars
# Edit terraform.tfvars to set region, cluster name, DB passwords, domain names, and other settings.
```

- Initialize Terraform and review the plan:

```bash
terraform init
terraform plan -var-file=terraform.tfvars
```

- Apply the plan (this creates infra and deploys Sentry):

```bash
terraform apply -var-file=terraform.tfvars
```

Notes:

- Terraform may create an EKS cluster and then apply Helm via a provider (or use a Helm release resource). Wait for the EKS cluster to be healthy before Helm installs complete.
- You can inspect outputs after apply with `terraform output` to find the cluster kubeconfig info, ingress hostname, and other endpoints.

Customizing Sentry Helm values

- Edit `templates/helm-sentry-values.yaml` to change Sentry settings (image, workers, ingress, storage, email, etc.). When you modify these values you will either: update the Helm release via Terraform (re-apply) or apply the Helm changes directly with `helm upgrade` depending on how your Terraform scripts manage the Helm release.

Accessing Sentry

- The ingress host or load balancer IP is exposed via Terraform outputs. Example:

```bash
terraform output ingress_hostname
# or check in AWS Console -> EC2/Load Balancer -> target
kubectl get svc -n <sentry-namespace>
```
