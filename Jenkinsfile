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

        stage('Deploy') {
            steps {
                withCredentials([sshUserPrivateKey(
                    credentialsId: 'target-ssh',
                    keyFileVariable: 'SSH_KEY',
                    usernameVariable: 'SSH_USER'
                )]) {
                    sh '''
                        scp -i "$SSH_KEY" -o StrictHostKeyChecking=no \
                            main "$SSH_USER@target:/tmp/main"
                    '''
                }
            }
        }
    }
}