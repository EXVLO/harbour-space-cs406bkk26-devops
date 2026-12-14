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
                        printf '%s' "$HUB_TOKEN" | docker login --username "$HUB_USER" --password-stdin
                        docker push "$IMAGE"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'target-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh '''
                        set -e
                        IMAGE="docker.io/exvlo/cs406-app:${BUILD_NUMBER}"

                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            "$SSH_USER@docker" "docker pull $IMAGE"

                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            "$SSH_USER@docker" \
                            "docker rm -f myapp >/dev/null 2>&1 || true; docker run -d --name myapp --restart unless-stopped -p 4444:4444 $IMAGE"

                        for i in $(seq 1 10); do
                            if curl -fsS http://docker:4444/ | grep -q '"Name":"Hello"'; then
                                echo "Health check passed"
                                exit 0
                            fi
                            sleep 2
                        done

                        echo "Health check failed: app did not return expected JSON"
                        exit 1
                    '''
                }
            }
        }
    }
}
