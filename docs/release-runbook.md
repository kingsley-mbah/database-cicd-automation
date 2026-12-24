# Release and rollback controls

## Promotion model

Dev → QA → staging → production. Every environment has separate identities, endpoints, parameter values, backups and access controls. Infrastructure state/stack and database schema history are independent. Use protected branches, peer review, a fixed commit SHA/approved artifact, and a release record. The sample Jenkins job selects one environment at a time; a release manager must confirm prior environment outcomes before promoting.

## Review gates

1. Validate source and run disposable database tests. Review schema compatibility, migration duration, lock and disk impact, large table patterns, privileges, and index write overhead.
2. For infrastructure, choose one owner. Terraform: review saved plan and exact target state/account/region; CloudFormation: review change-set replacements/deletions and exact ID. Approve before manual application. Keep plan/state logs private.
3. For schema, review Liquibase update-sql, status/history, pending changes, backups and app compatibility. Do not change already deployed changesets; add a new changeset with unique ID instead. Restrict schema deployment role.
4. Check PITR/restore rehearsal, active sessions/locks, workload peak, change window, migration concurrency and rollback deadline. No cross-job DDL during approval. Apply reviewed changes only.
5. Verify schema and application using least-privilege reads, business checks, query latency and error rates. Monitor after deployment, then record approval for next environment. A schema check alone is not proof that apps work.

## Expand-contract

Prefer additive backward-compatible migrations: add nullable/new structures, deploy app compatibility, backfill in bounded batches outside critical locks, validate data, enforce constraints in a separate approved change and drop old structures only after all consumers migrate. The sample status column with default is a small lab; benchmark on representative data and PostgreSQL versions. A normal index build can block writes; production teams may use CREATE INDEX CONCURRENTLY in a nontransactional changeset with reviewed failure handling and invalid-index cleanup.

## Rollback

The disposable harness rolls back only the third changeset (an index), verifies the synthetic row remains, then reapplies it. In real environments use history and rollback-count-sql/rollback-sql preview, select exact changeset/tag/count, verify dependencies and approval. Earlier example rollback commands DROP a column/table/schema and may destroy data. Never automatically execute them on a live database.

- Failed transaction: determine whether changes rolled back cleanly or partially applied before retrying.
- Compatible reversible change: preview exact rollback and measure impact.
- Data-changing or destructive migration: prefer roll-forward if safe; otherwise use approved recovery/PITR and reconcile writes. Snapshot restore creates a recovery database and is not instantaneous rollback.
- Infrastructure rollback: inspect state/stack and apply an approved remediation/change set. Terraform state rewind does not restore database data. CloudFormation rollback is not a data recovery guarantee.

## Evidence journal

Record actual test/deploy time, environment, commit, plan/checksum, approvals, pre/post checks, failures and resolution. Initial publication does not execute Terraform, CloudFormation, Jenkins or live Liquibase deployments. Never publish production data, credentials or sensitive identifiers.

### Test status

Local static checks cover XML structure and rollbacks, JSON cloud template safety properties, Terraform safety flags and secure JDBC URL parsing. The Docker integration test and Terraform provider checks are configured in GitHub Actions but have not been verified. No AWS resources were created.
