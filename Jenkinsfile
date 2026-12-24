pipeline {
    agent none
    options {
        disableConcurrentBuilds()
        timestamps()
        skipDefaultCheckout(true)
    }
    parameters {
        choice(name: 'DEPLOY_ENV', choices: ['none', 'dev', 'qa', 'staging', 'prod'],
               description: 'Default none: run tests only. A chosen environment requires approval.')
    }
    stages {
        stage('Validate and test') {
            agent { label 'db-ci-isolated' }
            steps {
                checkout scm
                sh 'python -m unittest discover -s tests -v'
                sh 'bash scripts/test_local.sh'
            }
            post { always { deleteDir() } }
        }
        stage('Review and deploy schema') {
            when {
                beforeAgent true
                allOf {
                    branch 'main'
                    expression { params.DEPLOY_ENV != 'none' }
                }
            }
            agent { label 'db-release-private' }
            options { timeout(time: 60, unit: 'MINUTES') }
            steps {
                checkout scm
                script {
                    // Credential IDs are chosen from a closed map, not arbitrary user input.
                    def envName = params.DEPLOY_ENV
                    def ids = [
                        dev: ['db-cicd-dev-url', 'db-cicd-dev-migrator'],
                        qa: ['db-cicd-qa-url', 'db-cicd-qa-migrator'],
                        staging: ['db-cicd-staging-url', 'db-cicd-staging-migrator'],
                        prod: ['db-cicd-prod-url', 'db-cicd-prod-migrator']
                    ][envName]
                    if (!ids) { error('Unknown environment') }
                    def bindings = [
                        string(credentialsId: ids[0], variable: 'LIQUIBASE_COMMAND_URL'),
                        usernamePassword(credentialsId: ids[1],
                            usernameVariable: 'LIQUIBASE_COMMAND_USERNAME',
                            passwordVariable: 'LIQUIBASE_COMMAND_PASSWORD')
                    ]
                    withEnv(['LIQUIBASE_COMMAND_CHANGELOG_FILE=liquibase/db.changelog-master.xml']) {
                        withCredentials(bindings) {
                            sh '''
                                set +x
                                python -c "import os; from scripts.verify_schema import parse_jdbc; parse_jdbc(os.environ['LIQUIBASE_COMMAND_URL'])"
                                mkdir -p results
                                liquibase validate
                                liquibase update-sql > results/preview.sql
                            '''
                        }
                        def previewHash = sh(script: 'sha256sum results/preview.sql | cut -d " " -f 1', returnStdout: true).trim()
                        archiveArtifacts artifacts: 'results/preview.sql', fingerprint: true
                        input message: "Review preview artifact and approve ${envName} schema deployment from ${env.GIT_COMMIT}; preview SHA256 ${previewHash}",
                              ok: 'Approve schema update', submitter: 'db-release-managers'
                        withCredentials(bindings) {
                            // Database history/state must be unchanged since the reviewed preview.
                            // Liquibase SQL headers can include timestamps, so do not hash a
                            // regenerated preview blindly. Release owners must prevent other
                            // deployment jobs and writes affecting DDL assumptions during review.
                            withEnv(["APPROVED_PREVIEW_HASH=${previewHash}"]) {
                                sh '''
                                    set +x
                                    test "$(sha256sum results/preview.sql | cut -d " " -f 1)" = "$APPROVED_PREVIEW_HASH"
                                    liquibase validate
                                    liquibase status --verbose
                                    liquibase update
                                    python scripts/verify_schema.py
                                '''
                            }
                        }
                    }
                }
            }
            post {
                failure { echo 'Stop promotion; inspect logs and DB state. Do not automatically run destructive rollback.' }
                always { deleteDir() }
            }
        }
    }
}
