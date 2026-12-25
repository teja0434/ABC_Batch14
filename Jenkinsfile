pipeline {
    agent any

    environment {
        RG = 'rg-jenkins-demo'
        VM = 'vm-jenkins-demo'
        VNET = 'vnet-jenkins-demo'
        SUBNET = 'subnet-demo'
        NIC = 'nic-jenkins-demo'
        LOCATION = 'centralindia'
        VM_SIZE = 'Standard_B2s'
        EMAIL_TO = 'recipient@example.com'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Azure Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'azure-sp',
                        usernameVariable: 'AZ_CLIENT_ID',
                        passwordVariable: 'AZ_CLIENT_SECRET'
                    ),
                    string(
                        credentialsId: 'azure-tenant',
                        variable: 'AZ_TENANT'
                    )
                ]) {
                    sh '''
                        set +x
                        az login \
                          --service-principal \
                          --username "$AZ_CLIENT_ID" \
                          --password "$AZ_CLIENT_SECRET" \
                          --tenant "$AZ_TENANT" \
                          --output none
                    '''
                }
            }
        }

        stage('Retrieve SSH Key') {
            steps {
                sh '''
                    az sshkey show \
                      --resource-group teja_rg \
                      --name teja_ssh \
                      --query publicKey \
                      --output tsv > "$HOME/teja_ssh.pub"

                    test -s "$HOME/teja_ssh.pub"
                '''
            }
        }

        stage('Create VM') {
            steps {
                sh '''
                    chmod +x provision-vm.sh
                    ./provision-vm.sh
                '''

                script {
                    env.VM_CREATED = 'true'
                    env.CREATED_AT_MS =
                        System.currentTimeMillis().toString()
                }
            }
        }

        stage('Creation Email') {
            steps {
                emailext(
                    to: "${EMAIL_TO}",
                    subject: "Azure VM Created: ${VM}",
                    body: """
                    Azure VM created successfully.

                    VM: ${VM}
                    Resource Group: ${RG}
                    Region: ${LOCATION}

                    Deallocation will be requested
                    after the 30-second countdown.
                    """
                )
            }
        }

        stage('Wait and Deallocate') {
            steps {
                script {
                    long elapsed =
                        System.currentTimeMillis() -
                        env.CREATED_AT_MS.toLong()

                    long remaining =
                        Math.max(0L, 30000L - elapsed)

                    if (remaining > 0L) {
                        sleep(
                            time: remaining,
                            unit: 'MILLISECONDS'
                        )
                    }
                }

                sh '''
                    chmod +x deallocate-vm.sh
                    ./deallocate-vm.sh
                '''
            }
        }
    }

    post {
        failure {
            script {
                if (env.VM_CREATED == 'true') {
                    sh '''
                        az vm deallocate \
                          --resource-group "$RG" \
                          --name "$VM" \
                          --output none
                    '''
                }
            }

            emailext(
                to: "${EMAIL_TO}",
                subject: "Azure VM Pipeline Failed",
                body: """
                Pipeline: ${JOB_NAME}
                Build: ${BUILD_NUMBER}

                Check the Jenkins console logs.
                """
            )
        }
    }
}
