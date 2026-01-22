def ansible_server_private_ip = "172.31.1.44"
def kubernetes_server_private_ip = "ec2-18-119-235-101.us-east-2.compute.amazonaws.com"

pipeline {
    agent any

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/Camcapxi/web_jenkings_ansible_kubernetes.git'
            }
        }

        stage('Send files to Ansible server') {
            steps {
                sshagent(['ansible-server']) {
                    sh """
                    scp -o StrictHostKeyChecking=no -r * ubuntu@${ansible_server_private_ip}:/home/ubuntu/
                    """
                }
            }
        }

        stage('Build Docker image') {
            steps {
                sshagent(['ansible-server']) {
                    sh """
                    ssh -o StrictHostKeyChecking=no ubuntu@${ansible_server_private_ip} '
                    cd /home/ubuntu &&
                    docker build -t ${JOB_NAME}:v-${BUILD_ID} . &&
                    docker tag ${JOB_NAME}:v-${BUILD_ID} leviathanosystem/${JOB_NAME}:v-${BUILD_ID} &&
                    docker tag ${JOB_NAME}:v-${BUILD_ID} leviathanosystem/${JOB_NAME}:latest
                    '
                    """
                }
            }
        }

        stage('Push Docker image') {
            steps {
                sshagent(['ansible-server']) {
                    withCredentials([string(credentialsId: 'dockerhub_passwd', variable: 'DOCKER_PASS')]) {
                        sh """
                        ssh -o StrictHostKeyChecking=no ubuntu@${ansible_server_private_ip} '
                        docker login -u leviathanosystem -p ${DOCKER_PASS} &&
                        docker push leviathanosystem/${JOB_NAME}:v-${BUILD_ID} &&
                        docker push leviathanosystem/${JOB_NAME}:latest
                        '
                        """
                    }
                }
            }
        }

        stage('Copy files to Kubernetes server') {
            steps {
                sshagent(['kubernetes-server']) {
                    sh """
                    scp -o StrictHostKeyChecking=no -r * ubuntu@${kubernetes_server_private_ip}:/home/ubuntu/
                    """
                }
            }
        }

        stage('Deploy with Ansible') {
            steps {
                sshagent(['ansible-server']) {
                    sh """
                    ssh -o StrictHostKeyChecking=no ubuntu@${ansible_server_private_ip} '
                    cd /home/ubuntu &&
                    ansible-playbook ansible-playbook.yml
                    '
                    """
                }
            }
        }
    }
}
