pipeline {
  agent {
    kubernetes {
      cloud 'kubernetes'
      defaultContainer 'git'
      yaml '''
apiVersion: v1
kind: Pod
spec:
  serviceAccountName: jenkins-agent
  containers:
    - name: git
      image: alpine/git:latest
      command:
        - cat
      tty: true
    - name: kaniko
      image: gcr.io/kaniko-project/executor:debug
      command:
        - /busybox/cat
      tty: true
'''
    }
  }

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  triggers {
    pollSCM('H/5 * * * *')
  }

  environment {
    AWS_REGION = 'eu-north-1'
    ECR_REPOSITORY = '322405785915.dkr.ecr.eu-north-1.amazonaws.com/lesson-8-9-ecr'
    GITOPS_REPOSITORY = 'https://github.com/mykolamayorov/DevOps-CI-CD-gitops.git'
    IMAGE_TAG = "${BUILD_NUMBER}"
  }

  stages {
    stage('Checkout') {
      steps {
        container('git') {
          git branch: 'lesson-8-9',
              url: 'https://github.com/mykolamayorov/DevOps-CI-CD-lesson-8-9.git'
        }
      }
    }

    stage('Build and Push to ECR') {
      steps {
        container('kaniko') {
          sh '''
            mkdir -p /kaniko/.docker

            cat > /kaniko/.docker/config.json <<'JSON'
{"credHelpers":{"322405785915.dkr.ecr.eu-north-1.amazonaws.com":"ecr-login"}}
JSON

            /kaniko/executor \
              --context="${WORKSPACE}/django-app" \
              --dockerfile="${WORKSPACE}/django-app/Dockerfile" \
              --destination="${ECR_REPOSITORY}:${IMAGE_TAG}"
          '''
        }
      }
    }

    stage('Update GitOps Repository') {
      steps {
        container('git') {
          withCredentials([
            usernamePassword(
              credentialsId: 'github-gitops',
              usernameVariable: 'GITHUB_USER',
              passwordVariable: 'GITHUB_TOKEN'
            )
          ]) {
            sh '''
              set -eu

              git clone "${GITOPS_REPOSITORY}" gitops
              cd gitops

              git config user.name "Jenkins CI"
              git config user.email "jenkins@localhost"

              sed -i "s/^[[:space:]]*tag:.*/  tag: ${IMAGE_TAG}/" charts/django-app/values.yaml

              git add charts/django-app/values.yaml
              git commit -m "Update Django image to ${IMAGE_TAG}"

              git -c credential.helper='!f() { echo "username=$GITHUB_USER"; echo "password=$GITHUB_TOKEN"; }; f' \
                push origin main
            '''
          }
        }
      }
    }
  }
}
