# Contributing

Thanks for your interest in contributing! Please follow these guidelines.

## Code of Conduct

See [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md)

## How to Contribute

### Reporting Issues

Include:
- Clear description
- Steps to reproduce
- Terraform and Azure CLI versions
- Error messages

### Pull Requests

1. Fork and create a branch
2. Make changes following standards below
3. Test thoroughly
4. Update docs
5. Submit PR

## Standards

### Terraform Code

```bash
# Format
terraform fmt -recursive

# Validate
terraform validate

# Security scan
tfsec .
```

**Requirements**:
- Use descriptive variable/output names
- Add descriptions to all variables/outputs
- Include validation rules
- Follow Azure naming conventions
- Mark sensitive outputs

### Project Structure

Each project must have:
- `main.tf` - Resources
- `variables.tf` - Inputs
- `outputs.tf` - Outputs
- `locals.tf` - Local values
- `terraform.tfvars.example` - Example config
- `README.md` - Documentation

### Documentation

- Update README when adding features
- Keep examples current
- Document breaking changes
- Add inline comments for complex logic

### Commit Messages

```
Add AKS autoscaling configuration

- Enable cluster autoscaler
- Set min/max node counts
- Configure scale-down delay

Fixes #123
```

## Testing

Before submitting:

```bash
./scripts/validate-all.sh
./scripts/format-all.sh
./scripts/security-scan.sh
```

## Security

- Never commit credentials
- Use Key Vault for secrets
- Mark sensitive outputs
- Enable encryption

## Questions?

- Check existing issues
- Review documentation
- Open a discussion

## License

By contributing, you agree to the MIT License.
