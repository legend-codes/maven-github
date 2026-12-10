
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
    }

    environment {
        DOCKER_IMAGE = 'muneebaziz/jenkins-docker'
        IMAGE_TAG = "build-${BUILD_NUMBER}"
        MAVEN_CMD = 'C:/ProgramData/chocolatey/lib/maven/apache-maven-3.10.2/bin/mvn.cmd'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Checking out source code...'
                checkout scm
            }
        }

        stage('Verify Tools') {
            steps {
                echo 'Checking Java...'
                bat 'java -version'

                echo 'Checking Maven...'
                bat 'call "%MAVEN_CMD%" -version'

                echo 'Checking Docker...'
                bat 'docker --version'
                bat 'docker info'
            }
        }

        stage('Application Build') {
            steps {
                echo 'Building Java application...'

                bat 'call "%MAVEN_CMD%" -B clean package'

                bat '''
                    if not exist "target\\app.jar" (
                        echo ERROR: target\\app.jar was not generated.
                        exit /b 1
                    )
                '''

                echo 'Application build successful!'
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
                echo 'Tagging Docker image...'

                bat 'docker tag "%DOCKER_IMAGE%:%IMAGE_TAG%" "%DOCKER_IMAGE%:latest"'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-pat',
                        usernameVariable: 'DOCKER_USERNAME',
                        passwordVariable: 'DOCKER_PASSWORD'
                    )
                ]) {
                    bat '''
                        @echo off

                        echo Logging in to Docker Hub...

                        echo %DOCKER_PASSWORD% | docker login -u "%DOCKER_USERNAME%" --password-stdin

                        if errorlevel 1 exit /b 1

                        echo Pushing build-specific image...

                        docker push "%DOCKER_IMAGE%:%IMAGE_TAG%"

                        if errorlevel 1 (
                            docker logout
                            exit /b 1
                        )

                        echo Pushing latest image...

                        docker push "%DOCKER_IMAGE%:latest"

                        if errorlevel 1 (
                            docker logout
                            exit /b 1
                        )

                        docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: Docker image pushed to Docker Hub!'
        }

        failure {
            echo 'FAILURE: Check the Jenkins Console Output.'
        }
    }
}
