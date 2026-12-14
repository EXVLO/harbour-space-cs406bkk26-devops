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
                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            "$SSH_USER@target" 'rm -f /tmp/main'

                        scp -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            main "$SSH_USER@target:/tmp/main"

                        ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            "$SSH_USER@target" 'nohup /tmp/main >/tmp/main.log 2>&1 </dev/null &'

                        for i in $(seq 1 10); do
                            if curl -fsS http://target:4444/ | grep -q '"Name":"Hello"'; then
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
