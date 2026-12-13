output "namespace" {
  description = "Kubernetes namespace containing Argo CD"
  value       = kubernetes_namespace_v1.argocd.metadata[0].name
}

output "release_name" {
  description = "Argo CD Helm release name"
  value       = helm_release.argocd.name
}

output "server_service_name" {
  description = "Argo CD server Kubernetes Service name"
  value       = "${var.release_name}-server"
}

output "applications_release_name" {
  description = "Helm release managing Argo CD Applications"
  value       = helm_release.applications.name
}
