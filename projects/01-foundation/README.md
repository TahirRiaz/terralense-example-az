# Foundation Layer

This project establishes the foundational infrastructure for the Terralense Azure demo environment.

## Purpose

The foundation layer provides:
- Core resource groups
- Virtual network and subnet architecture
- Network security groups
- Terraform state storage

## Resources Created

- **Resource Groups**: Main and network resource groups
- **Virtual Network**: VNet with multiple subnets for different workload types
  - AKS subnet (10.0.0.0/20)
  - App Services subnet (10.0.16.0/24)
  - Database subnet (10.0.17.0/24)
  - Management subnet (10.0.18.0/24)
- **Network Security Groups**: NSGs for each subnet
- **Storage Account**: For Terraform state management

## Dependencies

None - This is the first layer to deploy.

## Outputs

This project exports network and resource group information that is consumed by:
- Platform layer (02-platform)
- Application layer (03-application)
- Monitoring layer (04-monitoring)

## Usage

```bash
# Initialize Terraform
terraform init

# Review the plan
terraform plan

# Apply the configuration
terraform apply

# View outputs
terraform output
```

## Remote State

Other projects reference this state to get network and resource group information.
