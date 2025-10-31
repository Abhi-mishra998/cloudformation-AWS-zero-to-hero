#!/bin/bash
# ==============================================
# 🎯 CloudFormation Deployment Script
# This script deploys your infrastructure to AWS
# 🧹 AWS CloudFormation Cleanup Script
# Deletes stacks + S3 buckets across regions if already deployed
# Author: Abhishek Mishra 💪
# ==============================================

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
KEY_NAME="cloudformation-abhi"
DB_PASSWORD="Abhi12345678"
TEMPLATE_FILE="prod-stack.yaml"

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  CloudFormation Stack Deployment${NC}"
echo -e "${BLUE}========================================${NC}"
echo ""

# Function to check if AWS CLI is configured
check_aws_cli() {
    echo -e "${YELLOW}Checking AWS CLI configuration...${NC}"
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}ERROR: AWS CLI is not configured properly!${NC}"
        echo "Please run: aws configure"
        exit 1
    fi
    echo -e "${GREEN}✓ AWS CLI configured${NC}"
    echo ""
}

# Function to check if template file exists
check_template() {
    if [ ! -f "$TEMPLATE_FILE" ]; then
        echo -e "${RED}ERROR: Template file '$TEMPLATE_FILE' not found!${NC}"
        exit 1
    fi
    echo -e "${GREEN}✓ Template file found${NC}"
}

# Function to check if key pair exists in a region
check_key_pair() {
    local region=$1
    echo -e "${YELLOW}Checking for key pair '$KEY_NAME' in $region...${NC}"
    
    if aws ec2 describe-key-pairs --key-names "$KEY_NAME" --region "$region" &> /dev/null; then
        echo -e "${GREEN}✓ Key pair exists in $region${NC}"
        return 0
    else
        echo -e "${RED}✗ Key pair '$KEY_NAME' not found in $region${NC}"
        return 1
    fi
}

# Function to create key pair
create_key_pair() {
    local region=$1
    local filename="${KEY_NAME}-${region}.pem"
    
    echo -e "${YELLOW}Creating key pair '$KEY_NAME' in $region...${NC}"
    
    aws ec2 create-key-pair \
        --key-name "$KEY_NAME" \
        --region "$region" \
        --query 'KeyMaterial' \
        --output text > "$filename"
    
    chmod 400 "$filename"
    echo -e "${GREEN}✓ Key pair created and saved to $filename${NC}"
    echo -e "${YELLOW}IMPORTANT: Keep this file safe! You'll need it to SSH into your instances.${NC}"
}

# Function to check stack status
get_stack_status() {
    local stack_name=$1
    local region=$2
    
    aws cloudformation describe-stacks \
        --stack-name "$stack_name" \
        --region "$region" \
        --query 'Stacks[0].StackStatus' \
        --output text 2>/dev/null || echo "DOES_NOT_EXIST"
}

# Function to delete a stack
delete_stack() {
    local stack_name=$1
    local region=$2
    
    echo -e "${YELLOW}Deleting existing stack '$stack_name' in $region...${NC}"
    
    aws cloudformation delete-stack \
        --stack-name "$stack_name" \
        --region "$region"
    
    echo -e "${YELLOW}Waiting for stack deletion to complete...${NC}"
    echo "This may take 10-15 minutes. Please wait..."
    
    aws cloudformation wait stack-delete-complete \
        --stack-name "$stack_name" \
        --region "$region" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Stack deleted successfully${NC}"
        return 0
    else
        echo -e "${RED}✗ Stack deletion failed or timed out${NC}"
        return 1
    fi
}

# Function to handle existing stack
handle_existing_stack() {
    local stack_name=$1
    local region=$2
    local status=$3
    
    case "$status" in
        "DOES_NOT_EXIST")
            echo -e "${GREEN}✓ No existing stack found. Ready to create new stack.${NC}"
            return 0
            ;;
        "ROLLBACK_COMPLETE"|"ROLLBACK_FAILED"|"CREATE_FAILED"|"DELETE_FAILED")
            echo -e "${YELLOW} Stack exists in '$status' state${NC}"
            echo -e "${YELLOW}This stack needs to be deleted before creating a new one.${NC}"
            echo ""
            read -p "Do you want to delete it now? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                delete_stack "$stack_name" "$region"
                return $?
            else
                echo -e "${RED}Cannot proceed without deleting the failed stack.${NC}"
                return 1
            fi
            ;;
        "CREATE_COMPLETE"|"UPDATE_COMPLETE"|"UPDATE_ROLLBACK_COMPLETE")
            echo -e "${YELLOW} Stack already exists in '$status' state${NC}"
            echo "This will update the existing stack."
            echo ""
            read -p "Do you want to continue with update? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                return 0
            else
                echo -e "${YELLOW}Skipping deployment to $region${NC}"
                return 1
            fi
            ;;
        "CREATE_IN_PROGRESS"|"UPDATE_IN_PROGRESS"|"DELETE_IN_PROGRESS")
            echo -e "${RED}✗ Stack is currently in '$status' state${NC}"
            echo "Please wait for the current operation to complete."
            return 1
            ;;
        *)
            echo -e "${YELLOW}⚠ Stack is in '$status' state${NC}"
            read -p "Do you want to attempt deployment anyway? (y/n) " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                return 0
            else
                return 1
            fi
            ;;
    esac
}

# Function to deploy stack
deploy_stack() {
    local stack_name=$1
    local region=$2
    
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}Deploying to $region${NC}"
    echo -e "${BLUE}Stack Name: $stack_name${NC}"
    echo -e "${BLUE}========================================${NC}"
    
    # Check stack status
    echo -e "${YELLOW}Checking for existing stack...${NC}"
    local status=$(get_stack_status "$stack_name" "$region")
    echo -e "${YELLOW}Current stack status: $status${NC}"
    
    # Handle existing stack
    if ! handle_existing_stack "$stack_name" "$region" "$status"; then
        return 1
    fi
    
    # Check if key pair exists, create if not
    if ! check_key_pair "$region"; then
        read -p "Do you want to create the key pair? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            create_key_pair "$region"
        else
            echo -e "${RED}Skipping deployment to $region${NC}"
            return 1
        fi
    fi
    
    echo -e "${YELLOW}Starting deployment...${NC}"
    echo "This may take 10-15 minutes. Please wait..."
    echo ""
    
    aws cloudformation deploy \
        --stack-name "$stack_name" \
        --template-file "$TEMPLATE_FILE" \
        --region "$region" \
        --capabilities CAPABILITY_NAMED_IAM \
        --parameter-overrides \
            KeyName="$KEY_NAME" \
            DBPassword="$DB_PASSWORD" \
        --no-fail-on-empty-changeset
    
    if [ $? -eq 0 ]; then
        echo ""
        echo -e "${GREEN}✓ Stack deployed successfully to $region!${NC}"
        echo ""
        
        # Get stack outputs
        echo -e "${BLUE}Stack Outputs:${NC}"
        aws cloudformation describe-stacks \
            --stack-name "$stack_name" \
            --region "$region" \
            --query 'Stacks[0].Outputs[*].[OutputKey,OutputValue]' \
            --output table
        
        return 0
    else
        echo -e "${RED}✗ Stack deployment failed in $region${NC}"
        echo ""
        echo -e "${YELLOW}Checking recent events for errors...${NC}"
        aws cloudformation describe-stack-events \
            --stack-name "$stack_name" \
            --region "$region" \
            --max-items 5 \
            --query 'StackEvents[?ResourceStatus==`CREATE_FAILED` || ResourceStatus==`UPDATE_FAILED`].[LogicalResourceId,ResourceStatus,ResourceStatusReason]' \
            --output table
        return 1
    fi
}

# Function to delete all stacks (cleanup)
cleanup_all_stacks() {
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Cleanup: Delete All Stacks${NC}"
    echo -e "${BLUE}========================================${NC}"
    echo ""
    echo -e "${RED}⚠ WARNING: This will delete ALL resources in both regions!${NC}"
    echo "This includes:"
    echo "  - EC2 instances"
    echo "  - RDS databases"
    echo "  - Load Balancers"
    echo "  - NAT Gateways"
    echo "  - S3 buckets (if empty)"
    echo "  - All other resources"
    echo ""
    read -p "Are you ABSOLUTELY sure you want to delete everything? (yes/no) " -r
    echo
    if [[ $REPLY == "yes" ]]; then
        echo -e "${YELLOW}Deleting stacks...${NC}"
        
        # Delete Virginia
        local virginia_status=$(get_stack_status "abhi-virginia" "us-east-1")
        if [ "$virginia_status" != "DOES_NOT_EXIST" ]; then
            delete_stack "abhi-virginia" "us-east-1"
        else
            echo -e "${YELLOW}No stack found in us-east-1${NC}"
        fi
        
        # Delete Ohio
        local ohio_status=$(get_stack_status "abhi-ohio" "us-east-2")
        if [ "$ohio_status" != "DOES_NOT_EXIST" ]; then
            delete_stack "abhi-ohio" "us-east-2"
        else
            echo -e "${YELLOW}No stack found in us-east-2${NC}"
        fi
        
        echo -e "${GREEN}✓ Cleanup complete!${NC}"
    else
        echo -e "${YELLOW}Cleanup cancelled.${NC}"
    fi
}

# Main execution
main() {
    # Check for cleanup flag
    if [ "$1" == "--cleanup" ] || [ "$1" == "--delete" ]; then
        cleanup_all_stacks
        exit 0
    fi
    
    check_aws_cli
    check_template
    
    echo -e "${YELLOW}Ready to deploy!${NC}"
    echo ""
    
    # Ask which regions to deploy
    echo "Which regions do you want to deploy to?"
    echo "1) Both us-east-1 and us-east-2"
    echo "2) Only us-east-1 (Virginia)"
    echo "3) Only us-east-2 (Ohio)"
    read -p "Enter your choice (1-3): " -n 1 -r
    echo ""
    echo ""
    
    virginia_status=1
    ohio_status=1
    
    case "$REPLY" in
        1)
            deploy_stack "abhi-virginia" "us-east-1"
            virginia_status=$?
            echo ""
            echo -e "${BLUE}========================================${NC}"
            echo ""
            deploy_stack "abhi-ohio" "us-east-2"
            ohio_status=$?
            ;;
        2)
            deploy_stack "abhi-virginia" "us-east-1"
            virginia_status=$?
            ohio_status=2  # Skipped
            ;;
        3)
            deploy_stack "abhi-ohio" "us-east-2"
            ohio_status=$?
            virginia_status=2  # Skipped
            ;;
        *)
            echo -e "${RED}Invalid choice. Exiting.${NC}"
            exit 1
            ;;
    esac
    
    echo ""
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}  Deployment Summary${NC}"
    echo -e "${BLUE}========================================${NC}"
    
    if [ $virginia_status -eq 0 ]; then
        echo -e "${GREEN}✓ Virginia (us-east-1): SUCCESS${NC}"
    elif [ $virginia_status -eq 2 ]; then
        echo -e "${YELLOW}○ Virginia (us-east-1): SKIPPED${NC}"
    else
        echo -e "${RED}✗ Virginia (us-east-1): FAILED${NC}"
    fi
    
    if [ $ohio_status -eq 0 ]; then
        echo -e "${GREEN}✓ Ohio (us-east-2): SUCCESS${NC}"
    elif [ $ohio_status -eq 2 ]; then
        echo -e "${YELLOW}○ Ohio (us-east-2): SKIPPED${NC}"
    else
        echo -e "${RED}✗ Ohio (us-east-2): FAILED${NC}"
    fi
    
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "1. Go to AWS Console > CloudFormation to monitor your stacks"
    echo "2. Check the 'Outputs' tab for your application URLs"
    echo "3. Access your web app via the ALB DNS name"
    echo ""
    echo -e "${BLUE}Useful Commands:${NC}"
    echo "  Delete all stacks: ./deploy.sh --cleanup"
    echo "  View stack in console: https://console.aws.amazon.com/cloudformation"
    echo ""
    echo -e "${BLUE}Done!${NC}"
}

# Run main function
main "$@"