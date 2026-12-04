pipeline {
    agent { label 'windows-java21-agent' }
    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }
    triggers { pollSCM('H/5 * * * *') }
    parameters {
        booleanParam(name: 'SIMULATE_MISSING_JAR', defaultValue: false,
                     description: 'Variant 6: remove JAR after verification to test the quality gate')
    }
    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
                bat 'git rev-parse HEAD'
            }
        }
        stage('Toolchain') {
            steps {
                bat 'java -version'
                bat 'mvn -version'
                bat 'git --version'
            }
        }
        stage('Build and Verify') {
            steps { bat 'mvn -B -ntp clean verify' }
        }
        stage('Generate Reports') {
            steps {
                bat 'mvn -B -ntp surefire-report:report-only'
                bat 'mvn -B -ntp jacoco:report'
            }
        }
        stage('Verify JAR - Variant 6') {
            steps {
                script {
                    if (params.SIMULATE_MISSING_JAR) {
                        bat 'del /q target\\task-manager-cicd-1.0.0.jar'
                    }
                    if (!fileExists('target/task-manager-cicd-1.0.0.jar')) {
                        error('Variant 6: executable JAR is missing')
                    }
                    bat 'certutil -hashfile target\\task-manager-cicd-1.0.0.jar SHA256'
                    echo 'Variant 6: executable JAR exists'
                }
            }
        }
    }
    post {
        always {
            junit allowEmptyResults: true, testResults: 'target/surefire-reports/TEST-*.xml,target/failsafe-reports/TEST-*.xml'
            archiveArtifacts artifacts: 'target/surefire-reports/**,target/failsafe-reports/**,target/site/**', allowEmptyArchive: true
        }
        success {
            archiveArtifacts artifacts: 'target/task-manager-cicd-1.0.0.jar', fingerprint: true
        }
        failure { echo 'Pipeline failed: inspect Console Output and reports.' }
        unstable { echo 'Pipeline unstable: inspect test results.' }
        aborted { echo 'Pipeline aborted.' }
    }
}
