output "namespace" {
  description = "Kubernetes namespace containing Jenkins"
  value       = kubernetes_namespace_v1.jenkins.metadata[0].name
}

output "release_name" {
  description = "Jenkins Helm release name"
  value       = helm_release.jenkins.name
}

output "service_name" {
  description = "Jenkins controller Kubernetes Service name"
  value       = var.release_name
}
