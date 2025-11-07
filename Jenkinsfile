pipeline {
  agent any
  environment {
    DOCKERHUB_CRED = credentials('bhargavnani') // add in Jenkins credentials
    DOCKER_IMAGE = "bhargavnanicaptain/incident-aggregator"
  }
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }
    stage('Unit Tests') {
      steps {
        sh 'go test ./...'
      }
    }
    stage('Build Image') {
      steps {
        sh "docker build -t ${DOCKER_IMAGE}:$BUILD_NUMBER ."
      }
    }
    stage('Run Integration (Compose)') {
      steps {
        sh 'docker-compose -f docker-compose.yml up -d --build'
        sleep 5
        sh 'curl -f http://localhost:8082/health || (docker-compose -f docker-compose.yml logs && exit 1)'
      }
      post {
        always {
          sh 'docker-compose -f docker-compose.yml down'
        }
      }
    }
    stage('Push Image') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
          sh "echo $DH_PASS | docker login -u $DH_USER --password-stdin"
          sh "docker tag ${DOCKER_IMAGE}:$BUILD_NUMBER ${DOCKER_IMAGE}:latest"
          sh "docker push ${DOCKER_IMAGE}:$BUILD_NUMBER"
          sh "docker push ${DOCKER_IMAGE}:latest"
        }
      }
    }
    stage('Deploy to EC2') {
      steps {
        // Simple SSH deploy: pulls image on EC2 and restarts container (you must add SSH key/cmd)
        sshagent(['ec2-ssh-key-id']) {
          sh """
            ssh -o StrictHostKeyChecking=no ubuntu@52.207.230.95 '
              docker pull ${DOCKER_IMAGE}:$BUILD_NUMBER || true
              docker rm -f incident || true
              docker run -d --restart unless-stopped --name incident -p 8083:8080 ${DOCKER_IMAGE}:$BUILD_NUMBER
            '
          """
        }
      }
    }
  }
  post {
    success { echo "Pipeline succeeded" }
    failure { echo "Pipeline failed" }
  }
}
