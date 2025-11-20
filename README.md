# Terraform Multi-Account Infrastructure

A comprehensive Infrastructure as Code (IaC) solution for multi-account AWS deployments using Terraform, featuring automated CI/CD pipelines with CodePipeline, cross-account role management, and enterprise-grade security practices.

## 🏗️ Architecture Overview

This repository implements a sophisticated multi-account AWS infrastructure with the following key components:

### Central Tooling Account
- **CodeCommit Repository**: Source control for infrastructure code
- **CodePipeline**: Orchestrates the CI/CD workflow
- **CodeBuild Projects**: Executes validation, planning, and deployment
- **Cross-Account IAM Roles**: Secure deployment to target accounts
- **KMS Encryption**: Protects artifacts and state files
- **EventBridge**: Triggers pipeline on code commits
- **CloudWatch**: Monitoring and alerting
- **CloudTrail**: Audit logging

### Target Workload Accounts
- **DEV**: Development environment (cost-optimized)
- **QA**: Quality assurance environment
- **STAGING**: Pre-production environment (multi-region)
- **PROD**: Production environment (multi-region, high availability)

### Multi-Region Support
- **Primary Region**: us-east-1
- **Secondary Regions**: us-west-2, eu-central-1
- **Cross-Region Replication**: For production workloads

## 📁 Repository Structure

```
terraform-multiaccount-infra/
├── modules/                    # Reusable Terraform modules
│   ├── vpc/                   # VPC with public/private subnets
│   ├── alb/                   # Application Load Balancer
│   ├── iam/                   # Cross-account IAM roles
│   ├── kms/                   # KMS encryption keys
│   ├── cloudtrail/            # CloudTrail audit logging
│   ├── cloudwatch/            # CloudWatch monitoring
│   ├── eventbridge/           # EventBridge rules
│   ├── codecommit/            # CodeCommit repository
│   ├── codebuild/             # CodeBuild projects
│   └── codepipeline/          # CodePipeline configuration
├── environments/              # Environment-specific configurations
│   ├── dev/                   # Development environment
│   ├── qa/                    # QA environment
│   ├── staging/               # Staging environment
│   └── prod/                  # Production environment
├── pipelines/                 # CI/CD pipeline infrastructure
│   ├── main.tf               # Pipeline infrastructure
│   ├── variables.tf          # Pipeline variables
│   ├── outputs.tf            # Pipeline outputs
│   └── buildspecs/           # CodeBuild specifications
│       ├── tflint.yml        # Terraform linting
│       ├── checkov.yml       # Security scanning
│       ├── terraform-plan.yml # Infrastructure planning
│       └── terraform-apply.yml # Infrastructure deployment
├── policies/                  # IAM policies and trust relationships
│   ├── cross-account-trust-policy.json
│   └── deployment-permissions-policy.json
├── docs/                     # Additional documentation
├── .gitignore               # Git ignore rules
└── README.md               # This file
```

## 🚀 Quick Start

### Prerequisites

1. **AWS Accounts**: Set up separate AWS accounts for tooling and each environment
2. **AWS CLI**: Configure with appropriate permissions
3. **Terraform**: Version 1.0+ installed locally
4. **Git**: For repository management

### Initial Setup

1. **Clone the Repository**
   ```bash
   git clone https://github.com/yourusername/terraform-multiaccount-infra.git
   cd terraform-multiaccount-infra
   ```

2. **Configure Backend State**
   ```bash
   # Create S3 bucket for Terraform state
   aws s3 mb s3://your-terraform-state-bucket --region us-east-1

   # Create DynamoDB table for state locking
   aws dynamodb create-table \
     --table-name your-terraform-locks \
     --attribute-definitions AttributeName=LockID,AttributeType=S \
     --key-schema AttributeName=LockID,KeyType=HASH \
     --billing-mode PAY_PER_REQUEST
   ```

3. **Set Up Pipeline Infrastructure**
   ```bash
   cd pipelines

   # Copy and customize configuration files
   cp backend.conf.example backend.conf
   cp terraform.tfvars.example terraform.tfvars

   # Edit the files with your account IDs and configuration
   # Initialize and deploy the pipeline
   terraform init -backend-config=backend.conf
   terraform plan -var-file=terraform.tfvars
   terraform apply -var-file=terraform.tfvars
   ```

4. **Configure Cross-Account Roles**

   In each target account (dev, qa, staging, prod), create the cross-account deployment role:

   ```bash
   # Replace placeholders with actual values
   aws iam create-role \
     --role-name terraform-multiaccount-infra-cross-account-deployment-dev \
     --assume-role-policy-document file://policies/cross-account-trust-policy.json

   aws iam put-role-policy \
     --role-name terraform-multiaccount-infra-cross-account-deployment-dev \
     --policy-name DeploymentPermissions \
     --policy-document file://policies/deployment-permissions-policy.json
   ```

## 🔒 Security Best Practices

### Cross-Account Access
- **External ID**: Unique identifier for enhanced security
- **Least Privilege**: Minimal permissions for each role
- **Time-Limited Sessions**: 1-hour maximum session duration
- **Regional Restrictions**: Limited to approved AWS regions

### Encryption
- **KMS**: All artifacts and state files encrypted
- **Key Rotation**: Automatic annual key rotation
- **Cross-Account Keys**: Separate keys per environment

### Audit and Compliance
- **CloudTrail**: All API calls logged and monitored
- **VPC Flow Logs**: Network traffic analysis
- **Security Scanning**: Automated security compliance checks

## 🏭 CI/CD Pipeline

The pipeline implements a comprehensive deployment workflow:

### Pipeline Stages

1. **Source**
   - Triggers on commits to `main` branch
   - Pulls latest code from CodeCommit

2. **Validation**
   - **TFLint**: Terraform syntax and best practices
   - **Checkov**: Security and compliance scanning
   - **Format Check**: Terraform code formatting

3. **Development Deployment**
   - **Plan**: Generate deployment plan
   - **Apply**: Deploy to dev environment
   - **Validation**: Post-deployment checks

4. **QA Deployment**
   - **Manual Approval**: Required before QA deployment
   - **Plan & Apply**: Deploy to QA environment
   - **Testing Hook**: Integration with QA testing tools

5. **Staging Deployment**
   - **Manual Approval**: Required before staging deployment
   - **Multi-Region**: Deploy to primary and secondary regions
   - **Load Testing**: Performance validation

6. **Production Deployment**
   - **Manual Approval**: Final approval gate
   - **Blue-Green Strategy**: Zero-downtime deployment
   - **Monitoring**: Enhanced observability

### Pipeline Features

- **Parallel Execution**: Validation stages run concurrently
- **Artifact Management**: Secure storage of plans and outputs
- **Rollback Capability**: Quick rollback to previous versions
- **Notifications**: SNS alerts for pipeline status
- **Approval Gates**: Manual approvals for production changes

## 🌍 Multi-Region Deployment

### Supported Regions
- **us-east-1** (Primary): All environments
- **us-west-2** (Secondary): Staging and Production
- **eu-central-1** (Tertiary): Production only

### Regional Configuration
```hcl
# Environment-specific region settings
environment_configs = {
  dev = {
    enable_multi_region = false  # Single region for cost
  }
  staging = {
    enable_multi_region = true   # Multi-region testing
    regions = ["us-east-1", "us-west-2"]
  }
  prod = {
    enable_multi_region = true   # Full multi-region
    regions = ["us-east-1", "us-west-2", "eu-central-1"]
  }
}
```

## 📊 Monitoring and Observability

### CloudWatch Dashboards
- **Pipeline Metrics**: Build success rates, duration
- **Infrastructure Health**: Resource utilization, errors
- **Security Events**: Failed authentications, policy violations

### Alerting
- **Build Failures**: Immediate notification to DevOps team
- **Security Issues**: Critical security findings
- **Resource Limits**: Approaching service limits
- **Cost Anomalies**: Unexpected cost increases

### Logging
- **CloudTrail**: All AWS API calls
- **VPC Flow Logs**: Network traffic patterns
- **Application Logs**: Centralized log aggregation

## 🛠️ Environment Configuration

Each environment has specific configurations optimized for its purpose:

### Development
```hcl
# Cost-optimized configuration
vpc_cidr = "10.1.0.0/16"
enable_nat_gateway = false
instance_types = {
  web = "t3.micro"
  app = "t3.micro"
}
enable_cloudtrail = false
backup_retention = 1
```

### QA
```hcl
# Balanced configuration for testing
vpc_cidr = "10.2.0.0/16"
enable_nat_gateway = true
instance_types = {
  web = "t3.small"
  app = "t3.small"
}
enable_cloudtrail = true
backup_retention = 7
```

### Staging
```hcl
# Production-like configuration
vpc_cidr = "10.3.0.0/16"
enable_nat_gateway = true
enable_multi_region = true
instance_types = {
  web = "t3.medium"
  app = "t3.medium"
}
enable_cloudtrail = true
backup_retention = 14
```

### Production
```hcl
# High availability configuration
vpc_cidr = "10.0.0.0/16"
enable_nat_gateway = true
enable_multi_region = true
instance_types = {
  web = "t3.large"
  app = "t3.large"
}
enable_cloudtrail = true
backup_retention = 30
high_availability = true
```

## 🔧 Customization Guide

### Adding New Environments

1. **Create Environment Directory**
   ```bash
   cp -r environments/dev environments/uat
   ```

2. **Update Pipeline Configuration**
   ```hcl
   # In pipelines/variables.tf
   target_account_ids = {
     dev     = "111111111111"
     qa      = "222222222222"
     uat     = "555555555555"  # Add new environment
     staging = "333333333333"
     prod    = "444444444444"
   }
   ```

3. **Add CodeBuild Projects**
   - Update `pipelines/main.tf` with new CodeBuild projects
   - Add new pipeline stage in CodePipeline configuration

### Adding New Modules

1. **Create Module Directory**
   ```bash
   mkdir modules/rds
   ```

2. **Implement Module**
   - `main.tf`: Resource definitions
   - `variables.tf`: Input variables
   - `outputs.tf`: Output values

3. **Use Module in Environments**
   ```hcl
   module "database" {
     source = "../../modules/rds"
     # Configuration parameters
   }
   ```

### Customizing Buildspecs

Modify the buildspec files in `pipelines/buildspecs/` to:
- Add additional validation tools
- Include custom security checks
- Integrate with external systems
- Add environment-specific deployment steps

## 🐛 Troubleshooting

### Common Issues

#### Pipeline Failures
```bash
# Check CodeBuild logs
aws logs describe-log-groups --log-group-name-prefix /aws/codebuild/

# View specific build logs
aws logs get-log-events --log-group-name /aws/codebuild/project-name
```

#### Cross-Account Role Issues
```bash
# Verify role exists
aws iam get-role --role-name cross-account-deployment-role

# Check role policies
aws iam list-attached-role-policies --role-name cross-account-deployment-role
```

#### State Lock Issues
```bash
# Check lock status
aws dynamodb get-item \
  --table-name terraform-locks \
  --key '{"LockID":{"S":"bucket/path/terraform.tfstate"}}'

# Force unlock if necessary (use carefully)
terraform force-unlock LOCK_ID
```

#### Resource Conflicts
- Check for naming conflicts across regions
- Verify unique resource identifiers
- Review Terraform state for orphaned resources

### Debug Mode

Enable debug logging:
```bash
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform.log
terraform plan
```

## 📚 Additional Resources

### Documentation
- [AWS Multi-Account Best Practices](https://docs.aws.amazon.com/whitepapers/latest/organizing-your-aws-environment/organizing-your-aws-environment.html)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)
- [CodePipeline User Guide](https://docs.aws.amazon.com/codepipeline/latest/userguide/)

### Tools and Extensions
- **TFLint**: [https://github.com/terraform-linters/tflint](https://github.com/terraform-linters/tflint)
- **Checkov**: [https://www.checkov.io/](https://www.checkov.io/)
- **TFSec**: [https://aquasecurity.github.io/tfsec/](https://aquasecurity.github.io/tfsec/)

## 🤝 Contributing

1. **Fork the Repository**
2. **Create Feature Branch**: `git checkout -b feature/amazing-feature`
3. **Commit Changes**: `git commit -m 'Add amazing feature'`
4. **Push to Branch**: `git push origin feature/amazing-feature`
5. **Open Pull Request**

### Contribution Guidelines
- Follow Terraform best practices
- Include tests for new modules
- Update documentation
- Ensure security compliance
- Add appropriate tags and labels

## 📜 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

For support, please:
1. Check the troubleshooting section
2. Search existing issues
3. Create a new issue with detailed information
4. Contact the DevOps team at devops@yourcompany.com

## 🏷️ Tags

`terraform` `aws` `multi-account` `cicd` `codepipeline` `infrastructure-as-code` `devops` `cross-account` `security` `automation`

---

**Made with ❤️ by the DevOps Team**

For questions or support, reach out to our team or create an issue in this repository.