pipeline {
   agent any

   environment {
        DOCKERHUB_USER = "shreel1928"
        DOCKERHUB_REPO = "my-node-app"

        IMAGE_NAME = "shreel1928/my-node-app"

        CONTAINER_NAME = "cont-new"
        HOST_PORT = "3000"
        CONTAINER_PORT = "3000"

        PREVIOUS_IMAGE = ""
        DEPLOYMENT_STARTED = "false"
        DEPLOYMENT_SUCCESS = "false"
    }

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
                sh '''
                 echo " building docker image"
                 docker build -t shreel1928/my-node-app:latest .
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
 stage('Docker Hub Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASSWORD" | docker login \
                          -u "$DOCKER_USERNAME" \
                          --password-stdin
                    '''
                }
            }
        }

      
        stage('Tag Docker Hub Image') {
            steps {
                sh '''
                    echo "Tagging image for Docker Hub"

                    docker tag \
                      ${IMAGE_NAME}:${BUILD_NUMBER} \
                      ${IMAGE_NAME}:${BUILD_NUMBER}

                    docker tag \
                      ${IMAGE_NAME}:${BUILD_NUMBER} \
                      ${IMAGE_NAME}:latest

                    docker images
                '''
            }
        }

        
        stage('Push to Docker Hub') {
            steps {
                sh '''
                    echo "Pushing versioned image"

                    docker push ${IMAGE_NAME}:${BUILD_NUMBER}

                    echo "Pushing latest image"

                    docker push ${IMAGE_NAME}:latest
                '''
            }
        }

        // 8. Pull image from Docker Hub
        stage('Pull from Docker Hub') {
            steps {
                sh '''
                    echo "Pulling image from Docker Hub"

                    docker pull ${IMAGE_NAME}:${BUILD_NUMBER}

                    docker images 
                '''
            }
        }

        // 9. Capture currently running version
        stage('Capture Previous Deployment') {
            steps {
                script {
                    def previous = sh(
                        script: """
                            docker inspect \
                              --format='{{.Config.Image}}' \
                              ${CONTAINER_NAME} 2>/dev/null || true
                        """,
                        returnStdout: true
                    ).trim()

                    env.PREVIOUS_IMAGE = previous

                    echo "Previous image: ${env.PREVIOUS_IMAGE}"
                }
            }
        }

        // 10. Deploy new Apache container
        stage('Deploy node") {
            steps {
                script {
                    env.DEPLOYMENT_STARTED = "true"
                }

                sh '''
                    echo "Removing previous application container"

                    docker rm -f ${CONTAINER_NAME} || true

                    echo "Starting new container"

                    docker run -d \
                      --name ${CONTAINER_NAME} \
                      --restart unless-stopped \
                      -p ${HOST_PORT}:${CONTAINER_PORT} \
                      ${IMAGE_NAME}:${BUILD_NUMBER}

                    echo "Deployment container started"

                    docker ps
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
