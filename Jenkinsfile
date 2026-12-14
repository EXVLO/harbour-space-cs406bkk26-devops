pipeline {
    agent any

    tools {
        go '1.27.3'
    }

    stages {
        stage('Test') {
            steps {
                sh 'go test ./...'
            }
        }

        stage('Build') {
            steps {
                sh 'go build main.go'
            }
        }

        stage('Build and push image') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub',
                    usernameVariable: 'HUB_USER',
                    passwordVariable: 'HUB_TOKEN'
                )]) {
                    sh '''
                        set +x
                        IMAGE="docker.io/exvlo/cs406-app:${BUILD_NUMBER}"

                        docker build -t "$IMAGE" .
                        printf '%s' "$HUB_TOKEN" | docker login \
                            --username "$HUB_USER" --password-stdin
                        docker push "$IMAGE"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                withKubeConfig(
                    caCertificate: '',
                    clusterName: '',
                    contextName: '',
                    credentialsId: 'withKubeConfig',
                    namespace: '',
                    restrictKubeConfigAccess: false,
                    serverUrl: 'https://172.16.0.3:6443'
                ) {
                    sh '''
                        set -e
                        IMAGE="docker.io/exvlo/cs406-app:${BUILD_NUMBER}"
        
                        sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" k8s.yaml | kubectl apply -f -
                        kubectl rollout status deployment/myapp --timeout=120s
                    '''
                }
            }
        }
    }
}
