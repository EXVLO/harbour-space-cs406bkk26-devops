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
    }
}