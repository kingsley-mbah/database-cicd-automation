# Terraform path (alternative A)

Use existing private DB network resources; the module creates only an encrypted cluster and single instance. It does not configure the application network, pipeline database role, SNS alarms or a failover reader. Add a reader and test failover for a real HA design.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit sandbox inputs privately; select a supported Aurora engine/class.
aws sts get-caller-identity
terraform fmt -recursive
terraform init
terraform validate
terraform plan -out=review.tfplan
terraform show review.tfplan
# AFTER explicit owner approval, and only for the intended sandbox:
terraform apply review.tfplan
```

Use separate environment state, encrypted restricted remote state and locking for collaborative deployments, and commit the generated provider lock file. Terraform state/plans can expose identifiers; do not publish them. The module uses RDS-managed master credentials, not an embedded secret. Create a restricted Liquibase migrator role separately. Review maintenance schedule, cost and security group routes. Destroy requires an intentional deletion protection change, an available final snapshot identifier and separate review; retained snapshots can incur charges. Do not use this path for resources owned by CloudFormation.
