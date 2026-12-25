pipeline {
    agent any

    options {
        skipDefaultCheckout()
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        AWS_REGION = 'eu-west-2'

        ECR_REGISTRY = '123456789012.dkr.ecr.eu-west-2.amazonaws.com'

        ECR_REPO = "${ECR_REGISTRY}/redis-fastapi/python-api"

        IMAGE_TAG = "ci-${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test and Build') {
            steps {
                sh '''
                    docker build \
                        --platform linux/amd64 \
                        -t "$ECR_REPO:$IMAGE_TAG" .
                '''
            }
        }

        stage('Security Scan') {
            steps {
                sh '''
                    docker run --rm \
                        -v /var/run/docker.sock:/var/run/docker.sock \
                        aquasec/trivy:latest image \
                        --severity HIGH,CRITICAL \
                        --ignore-unfixed \
                        --exit-code 1 \
                        "$ECR_REPO:$IMAGE_TAG"
                '''
            }
        }

        stage('Push to ECR') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'aws-access-key-id',
                        variable: 'AWS_ACCESS_KEY_ID'
                    ),
                    string(
                        credentialsId: 'aws-secret-access-key',
                        variable: 'AWS_SECRET_ACCESS_KEY'
                    ),
                    string(
                        credentialsId: 'aws-session-token',
                        variable: 'AWS_SESSION_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x

                        aws ecr get-login-password \
                            --region "$AWS_REGION" |
                        docker login \
                            --username AWS \
                            --password-stdin "$ECR_REGISTRY"

                        docker push "$ECR_REPO:$IMAGE_TAG"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo "Published ${ECR_REPO}:${IMAGE_TAG}"
        }

        failure {
            echo 'Pipeline failed. Check the console output.'
        }

        always {
            sh '''
                docker logout "$ECR_REGISTRY" || true
            '''
        }
    }
}
