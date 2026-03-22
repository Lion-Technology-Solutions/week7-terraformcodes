# AWS VPC + EC2 Infrastructure with Terraform

This Terraform configuration deploys a complete AWS infrastructure in the `ca-central-1` region with the following components:

## Infrastructure Overview

### VPC and Networking
- **VPC CIDR Block**: 10.0.0.0/24 (256 IPs, supports 216 devices)
- **Public Subnet**: 10.0.0.0/25 (128 IPs) in ca-central-1a
- **Private Subnet**: 10.0.0.128/25 (128 IPs) in ca-central-1b
- **Internet Gateway**: For public subnet internet access
- **NAT Gateway**: For private subnet internet access through public subnet
- **Route Tables**: Separate routing for public and private subnets

### EC2 Instances
- **Public Instances**: 10 x t2.micro instances in public subnet
- **Private Instances**: 5 x t2.micro instances in private subnet
- **Bastion Host**: 1 x t2.micro bastion instance for SSH access to private instances
- **AMI**: ami-0559468e9990e58d5
- **Key Pair**: march22

### Security
- **Bastion Security Group**: Allows SSH port 22 from anywhere (0.0.0.0/0)
- **Public Instance Security Group**: SSH from bastion host, HTTP/HTTPS from anywhere
- **Private Instance Security Group**: SSH from bastion host, traffic from public subnet

### State Management
- **Backend**: S3 bucket named `2026-state` in ca-central-1
- **State File**: Encrypted and stored in S3
- **Lock Table**: DynamoDB table `terraform-locks` for state locking

## Prerequisites

1. **AWS Account**: Valid AWS credentials configured
2. **Terraform**: Version 1.0 or higher
3. **AWS CLI**: Optional but recommended for debugging
4. **SSH Keypair**: The SSH keypair named `march22` must exist in AWS ca-central-1 region
5. **S3 Bucket**: The S3 bucket `2026-state` must exist in ca-central-1 region
6. **DynamoDB Table**: Optional - the `terraform-locks` DynamoDB table for state locking

## File Structure

```
.
├── main.tf                      # Main configuration and local variables
├── provider.tf                  # AWS provider configuration
├── variables.tf                 # Variable definitions
├── vpc.tf                       # VPC, subnets, IGW, NAT, route tables
├── security_groups.tf           # Security groups for bastion and instances
├── bastion.tf                   # Bastion host instance
├── ec2.tf                       # Public and private EC2 instances
├── backend.tf                   # S3 backend configuration for state management
├── outputs.tf                   # Output values
├── terraform.tfvars.example     # Example variables file
├── .gitignore                   # Git ignore patterns
└── README.md                    # This file
```

## Usage

### 1. Clone or Initialize the Repository

```bash
cd AWS-VPC+EC2+BACKEND
```

### 2. Create terraform.tfvars File

Copy the example file and customize if needed:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
aws_region          = "ca-central-1"
key_pair_name       = "march22"
ami_id              = "ami-0559468e9990e58d5"
public_instance_count = 10
private_instance_count = 5
```

### 3. Initialize Terraform

```bash
terraform init
```

This will:
- Download required providers
- Initialize the S3 backend for state management
- Set up the working directory

### 4. Plan the Deployment

```bash
terraform plan -out=tfplan
```

Review the planned changes to ensure they match your expectations.

### 5. Apply the Configuration

```bash
terraform apply tfplan
```

This will provision all AWS resources and display output values including:
- VPC ID and CIDR blocks
- Subnet IDs
- Bastion host public IP
- Public and private instance IPs
- Security group IDs

### 6. Verify the Deployment

```bash
terraform show
```

Or use AWS CLI:

```bash
aws ec2 describe-instances --region ca-central-1
aws ec2 describe-vpcs --region ca-central-1
```

## Accessing Instances

### Bastion Host

```bash
ssh -i ~/path/to/march22.pem ec2-user@<bastion_public_ip>
```

### Private Instances (through Bastion)

```bash
# First, copy your private key to the bastion host
scp -i ~/path/to/march22.pem ~/path/to/march22.pem ec2-user@<bastion_public_ip>:~

# Then SSH into the bastion host
ssh -i ~/path/to/march22.pem ec2-user@<bastion_public_ip>

# From the bastion, SSH into private instance
ssh -i march22.pem ec2-user@<private_instance_ip>
```

Or use SSH ProxyJump:

```bash
ssh -i ~/path/to/march22.pem \
    -J ec2-user@<bastion_public_ip> \
    ec2-user@<private_instance_ip>
```

## Important Notes

### Security Considerations

1. **SSH Access**: The bastion security group allows SSH from anywhere (0.0.0.0/0). In production, restrict this to your IP address:
   ```hcl
   cidr_blocks = ["your.ip.address/32"]
   ```

2. **Key Management**: 
   - Keep your SSH private key (march22.pem) safe and never commit it to version control
   - The .gitignore file prevents accidental commits of sensitive files

3. **State File**: 
   - The S3 backend stores state with encryption enabled
   - State contains sensitive information including IP addresses

### S3 Backend Setup

Before applying, ensure your S3 bucket exists:

```bash
aws s3api create-bucket \
  --bucket 2026-state \
  --region ca-central-1 \
  --create-bucket-configuration LocationConstraint=ca-central-1
```

Enable versioning on the bucket:

```bash
aws s3api put-bucket-versioning \
  --bucket 2026-state \
  --versioning-configuration Status=Enabled
```

Optional: Create DynamoDB table for state locking:

```bash
aws dynamodb create-table \
  --table-name terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
  --region ca-central-1
```

## Outputs

After applying the configuration, you can retrieve outputs:

```bash
terraform output
```

To get specific outputs:

```bash
terraform output vpc_id
terraform output bastion_public_ip
terraform output public_instance_public_ips
terraform output private_instance_private_ips
```

## Cleanup

To destroy all resources created by this configuration:

```bash
terraform destroy
```

This will:
- Terminate all EC2 instances
- Delete the VPC and subnets
- Remove security groups
- Clean up all related resources

**Warning**: This will delete all resources. Ensure you have no important data before running this command.

## Troubleshooting

### Backend Initialization Error

If you encounter S3 backend errors, ensure:
- The S3 bucket exists in the correct region
- Your AWS credentials have permissions to access the bucket
- The bucket name is correct in backend.tf

### Instance Launch Failures

If instances fail to launch:
- Verify the AMI ID is correct and available in ca-central-1
- Check that the key pair exists in the region
- Review AWS CloudTrail logs for detailed error messages

### SSH Connection Issues

- Verify security groups allow SSH traffic
- Ensure you're using the correct key pair
- Check that instances have internet connectivity

## Architecture Diagram

```
                            Internet
                              |
                        [Internet Gateway]
                              |
        +-----------+----------+----------+-----------+
        |                                            |
   [Public Subnet]                         [Bastion Host]
   (10.0.0.0/25)                          (t2.micro)
        |                                     |
  [10 EC2 Instances]                    [Security Group]
  (t2.micro, public)                   - SSH port 22
        |
   [Route Table]
        |
   [NAT Gateway] <------- [Elastic IP]
        |
        |
   [Private Subnet]
   (10.0.0.128/25)
        |
   [5 EC2 Instances]
   (t2.micro, private)
        |
   [Route Table]
```

## Variables Reference

See [variables.tf](variables.tf) for complete variable definitions.

## Additional Resources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- [Terraform State Management](https://www.terraform.io/language/state)

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Review Terraform plan output before applying
3. Consult AWS CloudTrail logs for AWS API errors
4. Enable Terraform debug logging: `TF_LOG=DEBUG terraform plan`

## License

This Terraform configuration is provided as-is for infrastructure deployment.

## Version History

- **v1.0.0** (2026-03-22): Initial release with VPC, subnets, bastion, and EC2 instances
