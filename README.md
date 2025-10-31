

---

```markdown
# ☁️ AWS CloudFormation — Zero to Hero 🚀  
### 🏗️ Build, Deploy, and Manage Complete AWS Infrastructure using Infrastructure as Code (IaC)

![AWS](https://img.shields.io/badge/AWS-CloudFormation-orange?logo=amazon-aws&logoColor=white)
![IaC](https://img.shields.io/badge/IaC-Infrastructure%20as%20Code-blue)
![Bash](https://img.shields.io/badge/Shell-Bash-green)
![License](https://img.shields.io/badge/License-MIT-lightgrey)
![Status](https://img.shields.io/badge/Status-Production%20Ready-brightgreen)

---

## 🧠 Overview

Welcome to **`cloudformation-AWS-zero-to-hero`** — a **complete, production-grade AWS CloudFormation project** designed to take you from *zero → hero* in Infrastructure as Code (IaC).

This project automates the creation of a full AWS environment, covering networking, compute, databases, security, and monitoring — all written in **YAML** and **Bash**, following **AWS best practices**.

> 💡 Perfect for DevOps engineers, learners, and cloud professionals looking to master automation, scalability, and real-world AWS deployments.

---

## 🏗️ Architecture Overview

The infrastructure built by this stack includes:

```

```
            ┌────────────────────────────┐
            │       CloudFront CDN       │
            └────────────┬───────────────┘
                         │
                 ┌───────▼────────┐
                 │   S3 Bucket     │ (Static Assets)
                 └───────┬────────┘
                         │
             ┌───────────▼───────────┐
             │ Application Load Balancer │
             └───────────┬───────────┘
                         │
            ┌────────────▼─────────────┐
            │ EC2 Auto Scaling Group   │
            └────────────┬─────────────┘
                         │
          ┌──────────────▼──────────────┐
          │   RDS (Aurora PostgreSQL)   │
          └──────────────┬──────────────┘
                         │
           ┌─────────────▼─────────────┐
           │  CloudWatch Monitoring   │
           └─────────────┬─────────────┘
                         │
                  ┌──────▼──────┐
                  │  IAM Roles  │
                  └─────────────┘
```

````

---

## 💎 Key Features

✅ **CloudFormation Infrastructure as Code** — Fully automated AWS provisioning  
✅ **VPC Networking** — Custom VPC with public/private subnets, NAT & IGW  
✅ **Auto Scaling EC2 Instances** — Scalable web tier with Load Balancer  
✅ **RDS Databases** — Highly available Aurora PostgreSQL cluster  
✅ **S3 Storage** — Secure, versioned, and cost-optimized  
✅ **CloudFront CDN** — Global content delivery with caching  
✅ **Lambda Functions** — Event-driven serverless compute  
✅ **CloudWatch Monitoring** — Centralized metrics & logs  
✅ **IAM Roles & Security** — Least-privilege IAM access control  

> ✨ Modular design: Deploy components independently or as a full stack.

---

## 📂 Project Structure

```bash
cloudformation-AWS-zero-to-hero/
├── prod-stack.yaml      # Core infrastructure: VPC, EC2, RDS, IAM, ALB
├── s3-bucket.yml        # Standalone S3 bucket module (versioning + tags)
├── deploy.sh            # Automated deployment & cleanup script
├── cmd.txt              # Handy AWS CLI commands for debugging & validation
└── README.md            # Documentation (you’re here 😎)
````

---

## ⚙️ Prerequisites

### 🔧 Requirements

* AWS CLI configured (`aws configure`)
* IAM user with CloudFormation, EC2, S3, IAM, and RDS permissions
* Bash terminal (Linux/macOS or Git Bash for Windows)
* Existing EC2 Key Pair for SSH access

---

## 🚀 Deployment Steps

### 1️⃣ Validate your CloudFormation templates:

```bash
aws cloudformation validate-template --template-body file://prod-stack.yaml
```

### 2️⃣ Deploy the stack:

```bash
chmod +x deploy.sh
./deploy.sh
```

### 3️⃣ Monitor stack creation:

```bash
aws cloudformation describe-stacks --stack-name abhi-virginia --region us-east-1
```

### 4️⃣ Cleanup when done:

```bash
./deploy.sh --cleanup
```

> 🧹 Cleans up stacks, S3 buckets, and associated resources across multiple regions.

---

## 🔍 Troubleshooting Commands

**Describe failed stack events:**

```bash
aws cloudformation describe-stack-events \
  --stack-name abhi-virginia \
  --region us-east-1 \
  --query "StackEvents[?ResourceStatus=='CREATE_FAILED'].[LogicalResourceId,ResourceStatusReason]" \
  --output table
```

**List available Aurora versions:**

```bash
aws rds describe-db-engine-versions \
  --engine aurora-postgresql \
  --region us-east-1 \
  --query 'DBEngineVersions[*].[EngineVersion,Status]' \
  --output table
```

**Wait for deletion to complete:**

```bash
aws cloudformation wait stack-delete-complete \
  --stack-name abhi-ohio \
  --region us-east-2
```

---

## 🌍 Multi-Region Support

| Region                     | Code        | Description                          |
| -------------------------- | ----------- | ------------------------------------ |
| 🇺🇸 US East (N. Virginia) | `us-east-1` | Primary region                       |
| 🇺🇸 US East (Ohio)        | `us-east-2` | Secondary region (Disaster Recovery) |

---

## 🧾 Naming Convention

| Resource      | Example Name                            |
| ------------- | --------------------------------------- |
| Stack         | `abhi-virginia`, `abhi-ohio`            |
| S3 Bucket     | `abhi-virginia-app-bucket-<account-id>` |
| RDS Instance  | `abhi-db-instance`                      |
| Load Balancer | `abhi-app-lb`                           |

---

## 📊 Monitoring & Observability

* **CloudWatch Logs:** EC2, Lambda, and application logs
* **CloudWatch Alarms:** CPU utilization & health checks
* **SNS Notifications:** Real-time alerts on failure or scaling events
* **S3 Access Logs:** Tracked for audit and compliance

---

## 🛡️ Security Highlights

* IAM roles follow **least privilege** principle
* S3 buckets are **non-public** with versioning
* RDS instances are **private** and **encrypted**
* EC2 instances accessible only via key-based SSH
* Parameters encrypted using **AWS KMS**

---

## 💡 Future Enhancements

* Integrate **CodePipeline & CodeBuild** for CI/CD automation
* Add **Route53 + ACM SSL Certificates** for domain management
* Introduce **ECS Fargate / EKS** for container workloads
* Implement **Terraform comparison** version for multi-IaC learning
* Add **Cost optimization dashboard** using AWS Budgets

---

## 👨‍💻 Author

**Abhishek Mishra**
💼 DevOps & Cloud Engineer | AWS | Terraform | Ansible | CI/CD
📍 India
🔗 [LinkedIn](https://linkedin.com/in/abhishek-mishra) | [GitHub](https://github.com/abhishek-mishra)

> *“I automate the cloud, one YAML file at a time.”* ☁️💪

---

## 🌟 Show Your Support

If you found this project useful —
💖 Star the repo, 🪶 Fork it, and share it with your DevOps network!

> Let’s go from **Zero → Hero** in AWS CloudFormation 🚀

---

📜 **License:** MIT License © 2025 Abhishek Mishra

```

