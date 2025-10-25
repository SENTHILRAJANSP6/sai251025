pipeline {
  agent any

  environment {
    IMAGE_REPO = "412381778332.dkr.ecr.us-east-1.amazonaws.com/sai"
    SONAR_URL  = "http://<EC2_PUBLIC_IP>:9000"
    NEXUS_URL  = "http://<EC2_PUBLIC_IP>:8081"
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Build with Maven') {
      steps {
        sh 'mvn clean package -DskipTests=false'
      }
    }

    stage('SonarQube Analysis') {
      steps {
        withCredentials([string(credentialsId: 'sonar-token', variable: 'SONAR_TOKEN')]) {
          sh "mvn sonar:sonar -Dsonar.host.url=${SONAR_URL} -Dsonar.login=${SONAR_TOKEN}"
        }
      }
    }

    stage('Quality Gate') {
      steps {
        script {
          waitForQualityGate abortPipeline: true
        }
      }
    }

    stage('Deploy to Nexus') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'nexus-credentials', usernameVariable: 'NEXUS_USER', passwordVariable: 'NEXUS_PASSWORD')]) {
          sh '''
            cat > settings.xml <<EOF
            <settings>
              <servers>
                <server>
                  <id>nexus</id>
                  <username>${NEXUS_USER}</username>
                  <password>${NEXUS_PASSWORD}</password>
                </server>
              </servers>
            </settings>
            EOF
            mvn -s settings.xml deploy
          '''
        }
      }
    }

    stage('Build Docker Image') {
      steps {
        script {
          sh "docker build -t ${IMAGE_REPO}:${BUILD_NUMBER} ."
        }
      }
    }

    stage('Trivy Scan') {
      steps {
        sh "docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:latest image --exit-code 1 --severity HIGH,CRITICAL ${IMAGE_REPO}:${BUILD_NUMBER}"
      }
    }

    stage('Push to AWS ECR') {
      steps {
        sh '''
          aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin 412381778332.dkr.ecr.us-east-1.amazonaws.com
          docker push ${IMAGE_REPO}:${BUILD_NUMBER}
        '''
      }
    }
  }

  post {
    success {
      echo "✅ Build & push successful!"
    }
    failure {
      echo "❌ Pipeline failed!"
    }
  }
}
