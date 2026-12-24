# Security and engineering practices

- Keep network private. Scope DB port 5432 to approved app/runner sources. Existing network resources must be reviewed rather than assumed safe.
- Use AWS IAM roles and short-lived credentials. Infrastructure examples use RDS-managed master passwords; they never fetch secret values. Configure approved Secrets Manager integration or credentials bindings for a dedicated limited migrator. Restrict secret access and KMS permissions.
- Encrypt at rest, verify TLS certificates, use separate roles per environment, avoid public database endpoints, and keep state files and plans in encrypted restricted stores with locking.
- Separate CI untrusted source validation from release authority. Never run arbitrary pull-request code on a trusted production agent.
- Keep least privilege, immutable release records, protected branch approvals, isolated build agents, logging and reviewed emergency changes. Audit evidence must be sanitized before sharing.
- Deletion protection, snapshot policies and CI approval are safety controls, not proof of compliance or recoverability; test restores and review access.
- Pin provider/image versions or verified digests according to organizational policy, scan dependencies/images, review updates and commit generated lockfiles after verification. Example images use explicit version tags, not immutable digests.
