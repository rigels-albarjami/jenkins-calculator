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
                        sh 'venv/bin/pip install -r requirements-dev.txt'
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
                sh 'docker build --build-arg APP_VERSION=$GIT_COMMIT -t $IMAGE:$GIT_COMMIT .'
            }
        }
        stage('Smoke test image') {
            steps {
                sh '''
                    docker run -d --name smoke-$GIT_COMMIT $IMAGE:$GIT_COMMIT
                    for i in 1 2 3 4 5 6 7 8 9 10; do
                        if docker exec smoke-$GIT_COMMIT python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:5000/health').read().decode())"; then
                            exit 0
                        fi
                        sleep 1
                    done
                    echo "Health check failed. Container logs:"
                    docker logs smoke-$GIT_COMMIT
                    exit 1
                '''
            }
            post {
                always {
                    sh 'docker rm -f smoke-$GIT_COMMIT || true'
                }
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
        stage('Deploy') {
            when { branch 'main' }
            steps {
                sh '''
                    docker rm -f calculator || true
                    docker run -d --name calculator --restart unless-stopped -p 5050:5000 $IMAGE:$GIT_COMMIT
                '''
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'results.xml'
        }
        success {
            echo 'Everything OK: tested, packaged and (on main) deployed!'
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