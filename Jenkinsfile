pipeline {
    agent any

    stages {
        stage('Install Dependencies') {
            steps {
                bat 'npm ci'
            }
        }

        stage('Check Setup') {
            steps {
                bat 'npm run check:setup'
            }
        }

        stage('Run Regression Tests') {
            steps {
                bat 'npm run test:regression'
            }
        }
    }
}