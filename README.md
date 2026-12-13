# Lesson 8–9: Automated CI/CD with Jenkins and Argo CD

## 1. Project Overview

This project implements an automated CI/CD pipeline for a Django application deployed to Amazon EKS.

The solution uses Terraform to provision AWS infrastructure and install Jenkins and Argo CD through Helm.

Jenkins runs builds on Kubernetes agents, uses Kaniko to build Docker images, pushes them to Amazon ECR, and updates a separate GitOps repository.

Argo CD monitors the GitOps repository and automatically synchronizes the Django application with the Kubernetes cluster.

### Technologies

- Terraform
- Amazon VPC
- Amazon EKS
- Amazon ECR
- Amazon S3
- Amazon DynamoDB
- Kubernetes
- Helm
- Jenkins
- Kaniko
- Argo CD
- Docker
- Django
- PostgreSQL
- EKS Pod Identity
- Kubernetes Metrics Server

## 2. GitHub Repositories

### Main Repository

https://github.com/mykolamayorov/DevOps-CI-CD-lesson-8-9

Branch: `lesson-8-9`

Contains:
- Terraform infrastructure
- Jenkins and Argo CD modules
- Jenkinsfile
- Django application and Dockerfile
- Helm charts
- Kubernetes manifests
- Project documentation

### GitOps Repository

https://github.com/mykolamayorov/DevOps-CI-CD-gitops

Branch: `main`

Contains the Django Helm chart.

Jenkins automatically updates:

`charts/django-app/values.yaml`

Argo CD monitors this repository and deploys the specified Docker image.

## 3. CI/CD Architecture

```mermaid
flowchart TD
    A[Developer pushes code to GitHub] --> B[Jenkins SCM Polling]
    B --> C[Jenkins Kubernetes Agent]
    C --> D[Kaniko builds Django Docker image]
    D --> E[Push image to Amazon ECR]
    E --> F[Jenkins updates GitOps values.yaml]
    F --> G[Push GitOps changes to main]
    G --> H[Argo CD detects Git changes]
    H --> I[Argo CD synchronizes Helm chart]
    I --> J[Django Deployment on Amazon EKS]
    J --> K[AWS LoadBalancer]
```

### CI/CD Workflow

1. Developer pushes code to the `lesson-8-9` branch.
2. Jenkins detects changes using SCM polling.
3. Jenkins creates a Kubernetes build agent.
4. Kaniko builds the Django Docker image.
5. The image is pushed to Amazon ECR.
6. Jenkins updates the image tag in the GitOps repository.
7. Jenkins commits and pushes the changes to `main`.
8. Argo CD detects the updated Helm values.
9. Argo CD automatically synchronizes the Django Deployment.
10. Kubernetes deploys the new image.

## 4. Terraform Infrastructure

Terraform provisions:

- VPC with three public and three private subnets
- NAT Gateway
- Amazon ECR repository
- Amazon EKS cluster
- EKS managed worker nodes
- EBS CSI driver
- EKS Pod Identity Agent
- Kubernetes Metrics Server
- Jenkins through Helm
- Argo CD through Helm
- Argo CD Application
- IAM roles and policies

### Terraform Modules

```text
modules/
├── s3-backend/
├── vpc/
├── ecr/
├── eks/
├── jenkins/
└── argo_cd/
```

Terraform state is stored in Amazon S3.

The backend configuration uses DynamoDB for state locking.

The S3 bucket and DynamoDB table are managed separately through the `bootstrap/` configuration.

## 5. How to Apply Terraform

### Prerequisites

Install:

- Terraform
- AWS CLI
- kubectl
- Helm
- Git

Configure AWS CLI authentication with permissions to manage EKS, ECR, VPC, IAM, S3, and DynamoDB.

AWS region:

`eu-north-1`

### Step 1: Clone the Main Repository

```bash
git clone -b lesson-8-9 \
  https://github.com/mykolamayorov/DevOps-CI-CD-lesson-8-9.git

cd DevOps-CI-CD-lesson-8-9
```

### Step 2: Initialize the Terraform Backend

The backend must be created before initializing the main Terraform configuration.

```bash
terraform -chdir=bootstrap init
terraform -chdir=bootstrap plan
terraform -chdir=bootstrap apply
```

This creates:

- S3 bucket for Terraform state
- S3 versioning and encryption
- S3 public-access protection
- DynamoDB locking table

### Step 3: Configure GitOps Repository URL

Create `terraform.tfvars`:

```hcl
gitops_repo_url = "https://github.com/mykolamayorov/DevOps-CI-CD-gitops.git"
```

This file is excluded from Git by `.gitignore`.

### Step 4: Initialize Terraform

```bash
terraform init
terraform validate
terraform plan
```

### Step 5: Deploy AWS Infrastructure

Create the VPC, ECR, and EKS infrastructure first:

```bash
terraform apply \
  -target=module.vpc \
  -target=module.ecr \
  -target=module.eks
```

The deployment includes the EKS cluster and worker nodes.

### Step 6: Configure Kubernetes Access

```bash
aws eks update-kubeconfig \
  --region eu-north-1 \
  --name lesson-8-9-eks
```

Verify the worker nodes:

```bash
kubectl get nodes
```

### Step 7: Configure Persistent Storage

Jenkins requires the `gp3` StorageClass.

```bash
kubectl apply -f - <<'YAML'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: gp3
provisioner: ebs.csi.aws.com
parameters:
  type: gp3
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
allowVolumeExpansion: true
YAML
```

Verify:

```bash
kubectl get storageclass
```

### Step 8: Deploy Jenkins and Argo CD

```bash
terraform plan
terraform apply
```

Verify:

```bash
kubectl get pods -n jenkins
kubectl get pods -n argocd
```

## 6. How to Check the Jenkins Job

### Step 1: Access Jenkins

Forward the Jenkins service to your local computer:

```bash
kubectl port-forward -n jenkins svc/jenkins 8080:8080
```

Open:

http://localhost:8080

Sign in using the Jenkins administrator credentials stored in the Kubernetes Secret.

### Step 2: Open the Pipeline

In Jenkins:

1. Open the `django-ci-cd` job.
2. Select **Build History**.
3. Open a build number.
4. Select **Console Output**.

### Step 3: Verify Pipeline Stages

The Jenkinsfile contains these stages:

1. `Checkout`
2. `Build and Push to ECR`
3. `Update GitOps Repository`

Successful execution confirms that Jenkins:
- Checks out the Django source code
- Builds the Docker image using Kaniko
- Pushes the image to ECR
- Updates the GitOps repository
- Pushes the updated image tag to GitHub

### Step 4: Verify Automatic Builds

Jenkins uses SCM polling:

```text
H/5 * * * *
```

This checks GitHub approximately every five minutes.

When a new commit is detected, Jenkins automatically starts the pipeline.

To verify automatic triggering:

1. Open the Jenkins job.
2. Select **Git Polling Log**.
3. Check the detected Git revision.
4. Open the automatically started build.
5. Confirm that the build was triggered by an SCM change.

### Verified Jenkins Results

- Build #1: Failed due to an unsupported pipeline option; corrected.
- Build #2: Successful.
- Build #3: Successful.

The successful builds verified the Kaniko image build, ECR push, and GitOps repository update.

## 7. How to View the Result in Argo CD

### Step 1: Check Argo CD Application

```bash
kubectl get applications -n argocd
```

Expected result:

```text
NAME         SYNC STATUS   HEALTH STATUS
django-app   Synced        Healthy
```

### Step 2: Access the Argo CD Interface

Forward the Argo CD server:

```bash
kubectl port-forward svc/argocd-server \
  -n argocd 8081:443
```

Open:

https://localhost:8081

The browser may display a certificate warning because the local connection uses the Argo CD server's certificate.

### Step 3: Inspect the Application

In Argo CD:

1. Sign in.
2. Open the `django-app` Application.
3. Check the synchronization status.
4. Check the health status.
5. Inspect the Deployment, Service, ConfigMap, and HPA resources.

Expected:

- Sync Status: `Synced`
- Health Status: `Healthy`

### Step 4: Verify Kubernetes Deployment

```bash
kubectl get deployments -n default
kubectl get pods -n default
kubectl get hpa -n default
```

The Django Deployment should have two available replicas.

The HPA uses CPU utilization and is configured for 2–6 replicas.

### Step 5: Verify the Deployed Image

```bash
kubectl get deployment django-app-django \
  -n default \
  -o jsonpath='{.spec.template.spec.containers[0].image}{"\n"}'
```

The image tag should match the tag written by Jenkins to the GitOps repository.

## 8. Django Application

The Django application runs in Amazon EKS.

It uses:

- Django Deployment
- PostgreSQL Deployment
- Kubernetes ConfigMap
- Kubernetes Secret
- Horizontal Pod Autoscaler
- AWS LoadBalancer

The application is exposed through an AWS LoadBalancer on port 80.

The Django administration page is available at:

`http://LOAD_BALANCER_DNS/admin/`

The root URL `/` is not configured, so it returns a Not Found response.

### PostgreSQL

PostgreSQL 17 is deployed using:

`kubernetes/postgres/postgres.yaml`

The database service is named `db` and uses port `5432`.

The database password is supplied through the Kubernetes Secret `django-app-secret`.

The PostgreSQL manifest uses temporary `emptyDir` storage for this homework environment. Data is not preserved if the PostgreSQL pod is replaced.

## 9. Security

- GitHub credentials are stored in Jenkins Credentials.
- Jenkins uses credential ID `github-gitops`.
- ECR push permissions are granted through EKS Pod Identity.
- Jenkins agents use the `jenkins-agent` ServiceAccount.
- AWS access keys are not stored in the Jenkinsfile.
- Terraform state files are excluded from Git.
- `terraform.tfvars` is excluded from Git.
- Kubernetes Secret values are not committed to GitHub.

## 10. Verification Results

The following components were tested successfully:

| Component | Result |
|---|---|
| Terraform validation | Successful |
| EKS worker nodes | Ready |
| Jenkins controller | Running |
| Kubernetes Agent | Working |
| Kaniko Docker build | Successful |
| Amazon ECR image push | Successful |
| GitOps repository update | Successful |
| Argo CD synchronization | Synced |
| Argo CD health | Healthy |
| Django Deployment | 2/2 Ready |
| PostgreSQL | Running |
| Metrics Server | Running |
| HPA CPU metrics | Available |
| Django admin page | Accessible through LoadBalancer |

## 11. AWS Cleanup

The infrastructure is temporary and should be removed after completing the homework.

### Destroy Main Infrastructure

From the main project directory:

```bash
terraform destroy
```

Review the destruction plan before approving.

This removes Terraform-managed resources such as EKS, VPC, ECR, Jenkins, and Argo CD.

Kubernetes resources created manually may require separate cleanup before Terraform destroys the cluster.

### Destroy Terraform Backend

The backend is managed separately.

After the main infrastructure has been destroyed and its Terraform state is no longer required, the S3 backend and DynamoDB table can be removed.

The backend state is managed from:

`bootstrap/`

Do not destroy the backend before the main infrastructure.

## 12. Conclusion

This project demonstrates a working automated CI/CD pipeline using Jenkins, Kubernetes Agents, Kaniko, Amazon ECR, GitOps, Helm, Terraform, and Argo CD.

Jenkins automatically builds and publishes Docker images, updates the GitOps repository, and Argo CD synchronizes the application with Amazon EKS.

The deployment was verified successfully with Jenkins builds, Argo CD health checks, Kubernetes resource checks, and access to the Django administration page.
