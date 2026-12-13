variable "namespace" {
  description = "Kubernetes namespace for Jenkins"
  type        = string
  default     = "jenkins"
}

variable "release_name" {
  description = "Helm release name"
  type        = string
  default     = "jenkins"
}

variable "chart_version" {
  description = "Jenkins Helm chart version"
  type        = string
}

variable "storage_size" {
  description = "Persistent storage size for Jenkins"
  type        = string
  default     = "8Gi"
}

variable "storage_class" {
  description = "StorageClass for Jenkins persistent storage"
  type        = string
  default     = "gp3"
}
