
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'muneebaziz/jenkins-docker'
        IMAGE_TAG = "build-${BUILD_NUMBER}"
        PATH+MAVEN = 'C:/ProgramData/chocolatey/lib/maven/apache-maven-3.10.2/bin'
    }

    stages {
        stage('Application Build') {
            steps {
                echo 'Building Java application...'
                bat 'mvn clean package'
            }
        }

        stage('Docker Image Build') {
            steps {
                echo 'Building Docker image...'
                bat 'docker build -t "%DOCKER_IMAGE%:%IMAGE_TAG%" .'
            }
        }

        stage('Docker Image Tagging') {
            steps {
                bat 'docker tag "%DOCKER_IMAGE%:%IMAGE_TAG%" "%DOCKER_IMAGE%:latest"'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    bat '''
                        @echo off
                        echo %DOCKER_PASSWORD% | docker login -u "%DOCKER_USERNAME%" --password-stdin
                        if errorlevel 1 exit /b 1

                        docker push "%DOCKER_IMAGE%:%IMAGE_TAG%"
                        if errorlevel 1 exit /b 1

                        docker push "%DOCKER_IMAGE%:latest"
                        if errorlevel 1 exit /b 1

                        docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Docker image successfully pushed to Docker Hub!'
        }
        failure {
            echo 'Pipeline failed. Check the Jenkins console output.'
        }
    }
}
