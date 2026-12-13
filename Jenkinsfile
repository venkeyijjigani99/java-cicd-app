
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'venkeyijjigani/java-cicd-app'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Compile Java') {
            steps {
                sh 'mkdir -p build'
                sh 'javac -d build src/Main.java'
                sh 'java -cp build Main'
            }
        }

        stage('Build Docker Image') {
            steps {
                script {
                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short=7 HEAD',
                        returnStdout: true
                    ).trim()
                }

                sh 'docker build -t "$IMAGE_NAME:$IMAGE_TAG" .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKERHUB_USERNAME',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''
                        echo "$DOCKERHUB_TOKEN" | docker login \
                            -u "$DOCKERHUB_USERNAME" --password-stdin

                        docker push "$IMAGE_NAME:$IMAGE_TAG"

                        docker logout
                    '''
                }
            }
        }

        stage('Update GitOps Manifest') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'github-gitops-creds',
                        usernameVariable: 'GIT_USERNAME',
                        passwordVariable: 'GIT_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x

                        cat > "$WORKSPACE/git-askpass.sh" <<'EOF'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\\n' "$GIT_USERNAME" ;;
    *Password*) printf '%s\\n' "$GIT_TOKEN" ;;
esac
EOF

                        chmod +x "$WORKSPACE/git-askpass.sh"
                        export GIT_ASKPASS="$WORKSPACE/git-askpass.sh"
                        export GIT_TERMINAL_PROMPT=0

                        rm -rf gitops

                        git clone https://github.com/venkeyijjigani99/java-cicd-gitops.git gitops

                        cd gitops

                        sed -i "s|image: .*|image: $IMAGE_NAME:$IMAGE_TAG|" kubernetes/deployment/deployment.yaml

                        git config user.name "Jenkins CI"
                        git config user.email "jenkins@users.noreply.github.com"

                        git add kubernetes/deployment/deployment.yaml
                        git commit -m "Update Java app image to $IMAGE_TAG"
                        git push origin main

                        rm -f "$WORKSPACE/git-askpass.sh"
                    '''
                }
            }
        }
    }
}
