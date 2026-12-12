pipeline {
    agent any

    environment {
        IMAGE = 'rig97/jenkins-calculator'
    }

    stages {
        stage('Python CI') {
            agent {
                docker {
                    image 'python:3.12.16-slim'
                    reuseNode true
                }
            }
            stages {
                stage('Install') {
                    steps {
                        sh 'python3 -m venv venv'
                        sh 'venv/bin/pip install -r requirements.txt'
                    }
                }
                stage('Test') {
                    steps {
                        sh 'venv/bin/pytest --junitxml=results.xml'
                    }
                }
            }
        }
        stage('Build image') {
            steps {
                sh 'docker build -t $IMAGE:$GIT_COMMIT .'
            }
        }
        stage('Smoke test image') {
            steps {
                sh 'docker run --rm $IMAGE:$GIT_COMMIT'
            }
        }
        stage('Push image') {
            when { branch 'main' }
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                                  usernameVariable: 'DOCKER_USER',
                                                  passwordVariable: 'DOCKER_TOKEN')]) {
                    sh '''
                        export DOCKER_CONFIG="$WORKSPACE/.docker-config"
                        echo "$DOCKER_TOKEN" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push $IMAGE:$GIT_COMMIT
                        docker tag $IMAGE:$GIT_COMMIT $IMAGE:latest
                        docker push $IMAGE:latest
                        docker logout
                    '''
                }
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'results.xml'
        }
        success {
            echo 'Everything OK: tests passed and the image works!'
        }
        failure {
            echo 'Something broke: open the red stage and read the log.'
        }
        cleanup {
            sh 'docker rmi $IMAGE:$GIT_COMMIT $IMAGE:latest || true'
            deleteDir()
        }
    }
}