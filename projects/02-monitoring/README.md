# Monitoring Layer

This project sets up centralized monitoring and observability for the entire infrastructure.

## Purpose

The monitoring layer provides:
- Centralized logging with Log Analytics
- Application performance monitoring with Application Insights
- Alerting and notifications
- Azure Portal dashboard

## Resources Created

- **Log Analytics Workspace**: Central repository for logs and metrics
- **Application Insights**: APM for web applications
- **Action Groups**: Alert notification configuration
- **Metric Alerts**: Proactive monitoring alerts
- **Dashboard**: Unified view of infrastructure health

## Dependencies

- **Foundation Layer** (01-foundation): Uses remote state to get project metadata

## Remote State References

This project reads from:
- Foundation layer: project name, environment, location

## Outputs

This project exports monitoring IDs that are consumed by:
- Platform layer (03-platform)
- Application layer (04-application)

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan -var="tfstate_storage_account_name=<foundation-output>"

# Apply the configuration
terraform apply

# View outputs
terraform output
```

## Configuration

Before deploying, copy `terraform.tfvars.example` to `terraform.tfvars` and update:
- `tfstate_storage_account_name`: Get this from foundation layer output
- `alert_email_address`: Email for receiving alerts
