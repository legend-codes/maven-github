pipeline {
    agent any

    environment {
        DOCKER_IMAGE = "muneebaziz/jenkins-docker"
        IMAGE_TAG = "build-${BUILD_NUMBER}"
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/legend-codes/maven-github.git'
            }
        }

        stage('Application Build') {
            steps {
                echo 'Building Java application...'
                sh 'mvn clean package'
            }
        }

        stage('Docker Image Build') {
            steps {
                echo 'Building Docker image...'
                sh 'docker build -t $DOCKER_IMAGE:$IMAGE_TAG .'
            }
        }

        stage('Docker Image Tagging') {
            steps {
                sh '''
                    docker tag $DOCKER_IMAGE:$IMAGE_TAG \
                        $DOCKER_IMAGE:latest
                '''
            }
        }

