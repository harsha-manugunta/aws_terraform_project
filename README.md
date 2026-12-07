# AWS Terraform Infrastructure

This repository contains Terraform code to provision AWS infrastructure.

## Files

- `provider.tf` - AWS provider configuration
- `variable.tf` - Input variable definitions
- `main.tf` - Infrastructure resources
- `AWSTerraformInfra.jpg` - Architecture diagram

## Prerequisites

- Terraform >= 1.x
- AWS CLI configured
- AWS Account

## Usage

Initialize Terraform:

```bash
terraform init
```

Validate configuration:

```bash
terraform validate
```

Plan deployment:

```bash
terraform plan
```

Apply infrastructure:

```bash
terraform apply
```
