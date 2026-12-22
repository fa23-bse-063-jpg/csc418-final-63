
pipeline {
    agent any

    triggers {
        pollSCM('* * * * *')
    }

    options {
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        IMAGE_NAME = 'shopcalc-63'
        CONTAINER_NAME = 'shopcalc-63'
        REG_NO = 'FA23-BSE-063'
        APP_PORT = '8063'
        JAVA_HOME = '/usr/lib/jvm/java-17-amazon-corretto.x86_64'
        PATH = "${JAVA_HOME}/bin:${env.PATH}"
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn package -DskipTests'
                archiveArtifacts artifacts: 'target/shopcalc.jar',
                                 fingerprint: true
            }
        }

        stage('Docker Build') {
            steps {
                sh 'docker build -t $IMAGE_NAME:$BUILD_NUMBER .'
            }
        }

        stage('Manual Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: 'Approve ShopCalc deployment?',
                          ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

                    docker run -d \
                      --name "$CONTAINER_NAME" \
                      --restart unless-stopped \
                      -p "$APP_PORT:8080" \
                      -e REG_NO="$REG_NO" \
                      "$IMAGE_NAME:$BUILD_NUMBER"
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                sh '''
                    curl --fail --silent --show-error \
                      --retry 10 --retry-connrefused \
                      --retry-delay 2 --max-time 5 \
                      "http://localhost:$APP_PORT/health"

                    RESULT1=$(curl -fsS "http://localhost:$APP_PORT/score?x=5")
                    RESULT2=$(curl -fsS "http://localhost:$APP_PORT/score?x=10")

                    echo "Score x=5: $RESULT1 (expected 21)"
                    echo "Score x=10: $RESULT2 (expected 31)"

                    test "$RESULT1" = "21"
                    test "$RESULT2" = "31"

                    echo "Smoke tests passed"
                '''
            }
        }
    }

    post {
        success {
            echo 'SUCCESS: ShopCalc deployed and verified.'
        }

        failure {
            echo 'FAILURE: ShopCalc pipeline failed.'
        }

        always {
            sh 'docker image prune -a -f --filter label=app=shopcalc-63'
        }
    }
}
