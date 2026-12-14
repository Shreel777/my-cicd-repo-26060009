pipeline {
   agent any
   stages {
       stage('Checkout') {
            steps {
                 checkout scm
            }
        }

       stage('Build') {
           steps {
               sh '''npm install
              '''
           }
       }
       stage('Test') {
           steps {
               sh '''./jenkins/scripts/test.sh
           '''
           }
       }
             

        stage('Build Docker Image') {
            steps {
                sh '''docker build -t shreel1928/my-node-app:latest .
               '''
            }
        }

        stage('Run Docker Container') {
            steps {
                sh '''
               docker run -d --name cont-new -p 3001:3000 shreel1928/my-node-app:latest
               '''
            }
        }
    }

    post {
        always {
            echo 'Cleaning up...'
           // sh 'docker rm -f cont-new || true'
        }
    }
}
