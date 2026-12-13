resource "aws_eks_pod_identity_association" "jenkins_agent" {
  cluster_name = "lesson-8-9-eks"
  namespace    = kubernetes_service_account_v1.jenkins_agent.metadata[0].namespace
  service_account = kubernetes_service_account_v1.jenkins_agent.metadata[0].name
  role_arn     = aws_iam_role.jenkins_agent.arn

  depends_on = [
    aws_iam_role_policy.jenkins_ecr_push
  ]
}
