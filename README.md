# Database CI/CD automation — AWS, Jenkins, Liquibase

A personal database engineering reference project for safe infrastructure changes and version-controlled PostgreSQL schema deployments. It demonstrates Terraform or CloudFormation as alternative infrastructure owners, Jenkins approval gates, GitHub Actions ephemeral integration testing, Liquibase migration history and explicit rollback testing.

## Workflow

```mermaid
flowchart TB
    C["Git commit / pull request"] --> V["Static checks + disposable PostgreSQL"]
    V --> S["Liquibase preview, update, smoke test, rollback rehearsal"]
    S --> I["Infrastructure plan / CloudFormation change set (optional)"]
    I --> A["Human review and approval"]
    A --> D["Deploy to approved environment"]
    D --> Q["Smoke test and monitor"]
    Q --> G{"Accept?"}
    G -->|Yes| P["Promote same revision"]
    G -->|No| R["Stop promotion; approved rollback or roll-forward"]
```

## Scope and safeguards

- Terraform and CloudFormation are **alternatives**: never manage one cluster with both. Both use pre-existing approved security groups and private subnet groups, an encrypted Aurora PostgreSQL cluster, one provisioned instance, managed master credentials, logs, backups and deletion protection.
- Terraform plan and CloudFormation change-set execution are manual in this reference. No pipeline automatically applies AWS infrastructure.
- Jenkins runs local tests, previews a schema migration, requires an explicit approval and deploys only if configured for a protected main-branch job and a named environment. It uses fixed credentials bindings per environment, no real secrets in source.
- GitHub Actions runs a disposable Docker PostgreSQL test only, without AWS credentials.
- Liquibase tracks migrations and locks. The sample implements an initial schema, additive column, and index with explicit rollbacks. Test rollback of the last index only; reverting earlier schema/data changes is potentially destructive.
- The example is a lab, not a statement of production deployment or certification.

## Quick start (containerized integration lab)

Install Python 3, Bash, Docker Engine with Compose v2. The script generates an ephemeral local-only password and uniquely named isolated Compose project, performs schema validation, previews update SQL, applies changes, tests repeated update, previews and rehearses an index rollback, reapplies and validates. It deletes only the randomly named temporary containers and volume created for the test on exit.

```bash
python -m unittest discover -s tests -v
bash scripts/test_local.sh
```

Six offline unit tests passed at initial publication; shell syntax and YAML parsing also passed. Docker/Liquibase integration, Terraform validation and Jenkins controller execution remain unverified. No cloud account is necessary for the disposable test. The PostgreSQL service has no host port. For production use, see [release gates](docs/release-runbook.md) and [Jenkins setup](docs/jenkins.md).

## Layout

| Path | Purpose |
| --- | --- |
| terraform/ | Reusable module + sample environment inputs; manual plan/apply |
| cloudformation/ | Alternative Aurora stack template; manual change-set runbook |
| liquibase/ | Master changelog, ordered version-controlled changes and rollbacks |
| Jenkinsfile | Jenkins test / preview / approval / deploy / verification |
| .github/workflows/ | Offline and disposable integration CI |
| compose.yaml | Isolated PostgreSQL and Liquibase test environment |
| scripts/ | Test harness and schema verification tools |
| docs/ | Release, rollback, security and environment promotion guides |
| tests/ | Offline policy tests and SQL integration assertions |

## Operational note

The environment maps used by Jenkins must be created by an authorized administrator. Test with a disposable development database first; do not connect public PR builds to private production networks. Database migration roles must have only necessary privileges; the master user secret is not the routine application or pipeline credential.

## References

- [Terraform AWS RDS cluster](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster)
- [CloudFormation RDS DBCluster](https://docs.aws.amazon.com/AWSCloudFormation/latest/TemplateReference/aws-resource-rds-dbcluster.html)
- [CloudFormation change sets](https://docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/using-cfn-updating-stacks-changesets.html)
- [Jenkins declarative pipeline](https://www.jenkins.io/doc/book/pipeline/syntax/)
- [Liquibase PostgreSQL with Docker](https://docs.liquibase.com/pro/integration-guide-4-33/using-liquibase-and-postgresql-with-docker)
