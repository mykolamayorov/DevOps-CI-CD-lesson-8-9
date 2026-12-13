variable "namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "release_name" {
  description = "Argo CD Helm release name"
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "Argo CD Helm chart version"
  type        = string
  default     = "10.20.9"
}

variable "gitops_repo_url" {
  description = "GitHub repository URL containing the Django Helm chart"
  type        = string
}

variable "gitops_target_revision" {
  description = "Git branch monitored by Argo CD"
  type        = string
  default     = "main"
}

variable "gitops_chart_path" {
  description = "Path to the Django Helm chart in the GitOps repository"
  type        = string
  default     = "charts/django-app"
}
