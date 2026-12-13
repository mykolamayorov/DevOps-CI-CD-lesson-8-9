resource "kubernetes_namespace_v1" "jenkins" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "jenkins" {
  name       = var.release_name
  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  version    = var.chart_version
  namespace  = kubernetes_namespace_v1.jenkins.metadata[0].name

  values = [
    file("${path.module}/values.yaml")
  ]

  set = [
    {
      name  = "persistence.size"
      value = var.storage_size
    },
    {
      name  = "persistence.storageClass"
      value = var.storage_class
    }
  ]

  wait    = true
  timeout = 900
}
