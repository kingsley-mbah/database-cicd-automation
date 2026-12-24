# Jenkins configuration

This declarative pipeline is a reference for an approved Jenkins multibranch job, not an installed Jenkins controller. Use the Pipeline Declarative and Credentials Binding plugins; use a Docker-capable isolated CI agent and a separate trusted private release agent with Liquibase 4.33.x, PostgreSQL JDBC driver, Python/psycopg, Bash, sha256sum and trusted CA certificates.

Configure these credential IDs in the restricted release folder only:
| Environment | secret-text JDBC URL | username/password migrator |
| --- | --- | --- |
| dev | db-cicd-dev-url | db-cicd-dev-migrator |
| QA | db-cicd-qa-url | db-cicd-qa-migrator |
| staging | db-cicd-staging-url | db-cicd-staging-migrator |
| prod | db-cicd-prod-url | db-cicd-prod-migrator |

Use a URL of the form jdbc:postgresql://approved-private-host:5432/cicd_lab?sslmode=verify-full (no user/password in URL). Configure JDBC trust for Liquibase and PGSSLROOTCERT for the Python client using the approved CA bundle. Rotate credentials and scope migrator roles to the intended database and necessary objects. Use a separate non-owner application account. The CI job uses an ephemeral local database only.

- Labels: db-ci-isolated has Docker/Compose and no cloud/prod credentials. Only trusted reviewed main-branch releases may use db-release-private. Enforce this in Jenkins authorization, job configuration, network policy and agent allocation, not just a branch condition in a repo-controlled Jenkinsfile.
- Configure the actual authorized release manager group named db-release-managers (or modify to match organizational RBAC). Restrict stored preview artifact and console access; query text and schema metadata may be sensitive.
- Default DEPLOY_ENV=none. Tests always run; protected main branch plus a selected environment triggers schema preview and an approval. Use the same approved commit for dev, QA, staging and production. Verify previous environment sign-offs externally; the sample does not automatically enforce cross-environment promotion history.
- Liquibase's changelog lock serializes changes within a database. Also coordinate environment-wide locks and approvals across other release jobs. disableConcurrentBuilds protects this job only; it is not a cross-job deployment lock. Do not permit another schema change during preview/review. Re-preview/reapprove if pending history, environment or code changes.
- Jenkins archives the reviewed preview and hash and verifies that exact artifact is preserved; it does not execute the preview directly or compare it to a newly generated SQL plan. Liquibase update computes currently pending changes, making serialization and target integrity checks critical.
- Infra Terraform/CloudFormation workflows are documented separately. Do not attach AWS apply permissions to this schema job. Do not let public fork/PR builds reach release agents or credentials.
- If update or verification fails, halt promotion, inspect Liquibase status/history, locks, DB state, transaction/partial changes, and app impact. No automatic rollback.

Before enabling deployment, test the entire pipeline in a disposable development environment. Jenkins Groovy syntax/controller/plugin setup and live deployment were not verified during publication.
