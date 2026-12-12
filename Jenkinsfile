pipeline {
    
    agent any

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
                sh 'docker build -t jenkins-calculator:${GIT_COMMIT} .'
            }
        }
        stage('Smoke test image') {
            steps {
                sh 'docker run --rm jenkins-calculator:${GIT_COMMIT}'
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
            sh 'docker rmi jenkins-calculator:${GIT_COMMIT} || true'
            deleteDir()
        }
    }
}
