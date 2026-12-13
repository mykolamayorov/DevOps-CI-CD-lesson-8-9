resource "kubernetes_namespace_v1" "argocd" {
  metadata {
    name = var.namespace
  }
}

resource "helm_release" "argocd" {
  name       = var.release_name
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version
  namespace  = kubernetes_namespace_v1.argocd.metadata[0].name

  values = [
    file("${path.module}/values.yaml")
  ]

  wait    = true
  timeout = 900
}

resource "helm_release" "applications" {
  name      = "argocd-applications"
  chart     = "${path.module}/charts"
  namespace = kubernetes_namespace_v1.argocd.metadata[0].name

  values = [
    yamlencode({
      applications = [
        {
          name           = "django-app"
          namespace      = "default"
          project        = "default"
          repoURL        = var.gitops_repo_url
          targetRevision = var.gitops_target_revision
          path           = var.gitops_chart_path

          destination = {
            server    = "https://kubernetes.default.svc"
            namespace = "default"
          }

          syncPolicy = {
            automated = {
              prune    = true
              selfHeal = true
            }
            syncOptions = ["CreateNamespace=true"]
          }
        }
      ]
    })
  ]

  depends_on = [helm_release.argocd]
  wait       = true
  timeout    = 600
}
