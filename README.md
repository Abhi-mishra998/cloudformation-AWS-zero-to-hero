# ☁️ AWS CloudFormation — Zero to Hero 🚀

### 🏗️ Build, Deploy, and Manage Complete AWS Infrastructure using Infrastructure as Code (IaC)

![AWS](https://img.shields.io/badge/AWS-CloudFormation-orange?logo=amazon-aws&logoColor=white)
![IaC](https://img.shields.io/badge/IaC-Infrastructure%20as%20Code-blue)
![Bash](https://img.shields.io/badge/Shell-Bash-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)
![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)

---

## 🧠 Overview

Welcome to **`cloudformation-AWS-zero-to-hero`** — a **complete, production-grade AWS CloudFormation project** designed to take you from _zero → hero_ in Infrastructure as Code (IaC).

This project automates the creation of a full AWS environment, covering networking, compute, databases, security, storage, content delivery, serverless functions, messaging, and monitoring — all written in **YAML** and **Bash**, following **AWS best practices**.

> 💡 Perfect for DevOps engineers, learners, and cloud professionals looking to master automation, scalability, and real-world AWS deployments.

---

## 🏗️ Architecture Overview

The infrastructure built by this stack includes a comprehensive, production-ready AWS environment:

### 🌐 Networking Layer

- **VPC**: Custom VPC with CIDR `10.0.0.0/16` for isolation.
- **Subnets**: 2 Public subnets (for ALB and NAT) and 2 Private subnets (for EC2 instances and RDS).
- **Internet Gateway**: Enables internet access for public resources.
- **NAT Gateway**: Allows private subnet resources to access the internet securely.
- **Route Tables**: Separate routing for public and private subnets.

### 🔒 Security Layer

- **Security Groups**:
  - ALB Security Group: Allows HTTP/HTTPS from anywhere.
  - App Security Group: Allows HTTP from ALB and SSH from VPC.
  - RDS Security Group: Allows PostgreSQL (port 5432) from app servers only.
- **IAM Roles & Policies**: EC2 role with CloudWatch and S3 access; Lambda role with SNS publish permissions.
- **Public Access Blocking**: S3 buckets configured to block all public access.

### ⚡ Compute Layer

- **Auto Scaling Group (ASG)**: Scales EC2 instances (t3.small by default) from 2-4 instances based on demand.
- **Launch Template**: Pre-configured with AMI, instance type, IAM profile, and user data for Nginx setup.
- **Application Load Balancer (ALB)**: Distributes traffic across instances with health checks.

### 🗄️ Database Layer

- **Aurora PostgreSQL Cluster**: Multi-AZ setup with primary and replica instances.
- **DB Subnet Group**: Spans private subnets for high availability.
- **Encryption & Backups**: Encrypted storage, automated backups (7-day retention), performance insights enabled.

### 🪣 Storage & CDN Layer

- **S3 Bucket**: Versioned, encrypted bucket for application assets.
- **CloudFront Distribution**: Global CDN with Origin Access Identity (OAI) for secure S3 access.
- **Lifecycle Policies**: Automatic deletion of old versions after 30 days.

### 🚀 Serverless & Messaging Layer

- **AWS Lambda**: Python function for processing tasks, triggered via SNS.
- **Amazon SQS**: Queue for asynchronous message processing.
- **Amazon SNS**: Topic for alerts and notifications.

### 📊 Monitoring & Logging Layer

- **CloudWatch Alarms**: CPU utilization (>80%) and unhealthy host count alerts.
- **CloudWatch Logs**: Centralized logging with 30-day retention.
- **CloudWatch Agent**: Installed on EC2 instances for metrics collection.

### 📈 High-Level Architecture Diagram

```
Internet
    ↓
[CloudFront CDN]
    ↓
[S3 Bucket] ←→ [Lambda Function]
    ↓              ↓
[Application Load Balancer] ←→ [SNS Topic]
    ↓
[Auto Scaling Group (EC2)]
    ↓
[Aurora PostgreSQL Cluster]
    ↓
[Private Subnets] ←→ [NAT Gateway]
    ↓
[VPC with Public/Private Subnets]
```

---

## 📋 Prerequisites

Before deploying, ensure you have:

- **AWS Account**: With appropriate permissions (CloudFormation, EC2, RDS, S3, etc.).
- **AWS CLI**: Installed and configured (`aws configure`).
- **Bash**: For running the deployment script (Linux/macOS/Windows with WSL/Git Bash).
- **EC2 Key Pair**: The script can create one, or use an existing one named `cloudformation-abhi`.
- **Permissions**: Your AWS user/role must have:
  - CloudFormation full access
  - EC2 full access
  - RDS full access
  - S3 full access
  - IAM full access
  - Lambda full access
  - SNS/SQS full access

---

## 🚀 Quick Start

### 1. Clone or Download the Repository

```bash
git clone https://github.com/your-repo/cloudformation-AWS-zero-to-hero.git
cd cloudformation-AWS-zero-to-hero
```

### 2. Make the Script Executable

```bash
chmod +x deploy.sh
```

### 3. Deploy the Infrastructure

Run the deployment script:

```bash
./deploy.sh
```

The script will:

- Check AWS CLI configuration
- Validate the CloudFormation template
- Handle existing stacks (update or delete as needed)
- Create EC2 key pairs if missing
- Deploy to selected regions (us-east-1, us-east-2, or both)
- Display stack outputs upon success

### 4. Access Your Application

After deployment, use the outputs from the script or AWS Console:

- **ALB URL**: `http://<ALB-DNS-Name>`
- **CloudFront URL**: `https://<CloudFront-Domain>`
- **Database Endpoint**: `<Aurora-Endpoint>` (port 5432)

---

## 📖 Usage

### Accessing Resources

- **Web Application**: Visit the ALB URL to see the sample Nginx page.
- **SSH to EC2**: Use the generated key pair: `ssh -i cloudformation-abhi-<region>.pem ec2-user@<instance-public-dns>`
- **Database**: Connect using PostgreSQL client: `psql -h <endpoint> -p 5432 -U appadmin -d appdb`
- **S3 Bucket**: Upload files via AWS CLI or Console.
- **CloudFront**: Access static assets globally.

### Monitoring

- Check CloudWatch dashboards for metrics.
- View logs in CloudWatch Logs group `/aws/<stack-name>/application`.
- Alarms will notify via SNS if thresholds are breached.

### Scaling

- ASG automatically scales based on load.
- Manually adjust min/max sizes in CloudFormation parameters.

---

## 🧹 Cleanup

To delete all resources and avoid charges:

```bash
./deploy.sh --cleanup
```

This will:

- Delete CloudFormation stacks in both regions
- Remove all associated resources (EC2, RDS, ALB, etc.)
- Note: S3 buckets must be emptied manually if they contain objects

For manual cleanup, refer to `cmd.txt` for individual commands.

---

## 🔧 Troubleshooting

### Common Issues

1. **Stack Creation Fails**

   - Check CloudFormation events: `aws cloudformation describe-stack-events --stack-name abhi-virginia --region us-east-1`
   - Validate template: `aws cloudformation validate-template --template-body file://prod-stack.yaml`

2. **Key Pair Issues**

   - Ensure key pair exists or let the script create it.
   - Check permissions: `aws ec2 describe-key-pairs --region us-east-1`

3. **Database Connection**

   - Verify security groups allow access from your IP.
   - Check RDS status: `aws rds describe-db-instances --region us-east-1`

4. **S3 Access Denied**
   - Ensure CloudFront OAI is configured correctly.
   - Check bucket policy and public access blocks.

### Logs and Debugging

- Real-time events: `watch -n 5 "aws cloudformation describe-stack-events --stack-name abhi-virginia --region us-east-1 --max-items 5 --output table"`
- Stack outputs: `aws cloudformation describe-stacks --stack-name abhi-virginia --region us-east-1 --query "Stacks[0].Outputs"`

For more commands, see `cmd.txt`.

---

## 📁 Project Structure

```
cloudformation-AWS-zero-to-hero/
├── prod-stack.yaml      # Main CloudFormation template
├── s3-bucket.yml        # S3 bucket template
├── deploy.sh            # Deployment script
├── cmd.txt              # Command reference
└── README.md            # This file
```

---

## 🤝 Contributing

Contributions are welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Test your changes
4. Submit a pull request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- AWS CloudFormation documentation
- Best practices from AWS Well-Architected Framework
- Community contributions and feedback

---

**Happy Deploying! 🚀** If you have questions, open an issue or reach out.

#Author: Abhishek-Mishra
