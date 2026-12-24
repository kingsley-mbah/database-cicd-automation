# CloudFormation path (alternative B)

This stack uses the same design concept as Terraform, but **must create separate resources** with its own names/state. Existing approved private subnet group and SGs are prerequisites. A single compute instance is for the lab, not full writer/reader HA. The cluster has snapshot deletion/update-replace policy and deletion protection enabled; these are separate safeguards.

Copy the example parameters to a private file outside the repository and replace placeholders. Choose an available Aurora engine/class and validate network scope. For a new sandbox stack:
```bash
aws sts get-caller-identity
aws cloudformation validate-template --template-body file://cloudformation/aurora.json
aws cloudformation create-change-set --stack-name cicd-cfn-dev \
  --change-set-name first-review --change-set-type CREATE \
  --template-body file://cloudformation/aurora.json \
  --parameters file://$HOME/cicd-cfn-parameters.json
aws cloudformation wait change-set-create-complete --stack-name cicd-cfn-dev --change-set-name first-review
aws cloudformation describe-change-set --stack-name cicd-cfn-dev --change-set-name first-review
# Execute only after explicit approval for the reviewed change-set ID and region.
# aws cloudformation execute-change-set --change-set-name "$APPROVED_CHANGE_SET_ARN"
```
For an existing stack use UPDATE and review replacements/deletions. A change set does not guarantee successful deployment. Check stack events and RDS recovery state after execution. If rejecting a change, delete only the unused change set per policy. CloudFormation rollback is not a data restore. Deletion requires disabling protection under approved change control; snapshots may persist and cost money. Do not use both IaC tools against the same cluster.
