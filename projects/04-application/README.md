# Application Layer

This project deploys application-level resources including web hosting, database, and storage.

## Purpose

The application layer provides:
- App Service (Web App) for hosting web applications
- PostgreSQL Flexible Server for database
- Storage Account for file storage
- Integration with Key Vault, Application Insights, and Log Analytics

## Resources Created

- **App Service**: Linux-based web app with:
  - Node.js 18 LTS runtime
  - Managed identity
  - Application Insights integration
  - Health check endpoint
  - Auto-scaling capabilities
- **PostgreSQL Flexible Server**:
  - Zone-redundant high availability
  - Version 15
  - 7-day backup retention
  - Integrated with Key Vault for password storage
- **Storage Account**:
  - Blob versioning enabled
  - Two containers: uploads and backups
  - Soft delete enabled
- **IAM Roles**: App Service access to Key Vault and Storage

## Dependencies

- **Foundation Layer** (01-foundation): Network, subnets, project metadata
- **Monitoring Layer** (02-monitoring): Application Insights, Log Analytics
- **Platform Layer** (03-platform): Key Vault

## Remote State References

This project reads from:
- Foundation layer: Project metadata, random suffix
- Monitoring layer: Application Insights keys
- Platform layer: Key Vault ID

## Outputs

This project exports application connection information including:
- App Service URL
- Database connection details
- Storage account information

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan -var="tfstate_storage_account_name=<foundation-output>"

# Apply the configuration
terraform apply

# View the App Service URL
terraform output app_service_url

# View all connection information
terraform output connection_info
```

## Application Configuration

The App Service is configured with the following environment variables:
- `APPINSIGHTS_INSTRUMENTATIONKEY`: Application Insights key
- `DATABASE_HOST`: PostgreSQL server FQDN
- `DATABASE_NAME`: Database name
- `DATABASE_USER`: Database admin username
- `STORAGE_ACCOUNT_NAME`: Storage account name

The database password is stored in Key Vault and can be accessed by the App Service using its managed identity.

## Security

- Database password is randomly generated and stored in Key Vault
- App Service uses managed identity for authentication
- Storage Account uses RBAC for access control
- All traffic uses TLS 1.2 or higher
