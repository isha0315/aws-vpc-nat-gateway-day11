# AWS VPC with NAT Gateway & Private EC2 Instance (Day 11)

## Project Overview
This project provisions a custom **AWS VPC** containing both a **public subnet** and a **private subnet** using **Terraform (Infrastructure as Code)**. An EC2 instance in the private subnet has no public IP address and is protected from inbound internet traffic, while outbound internet access (for updates and package installation) is securely routed through a **NAT Gateway**.

## Architecture Diagram
```mermaid
flowchart TB
    Internet((Internet))
    subgraph VPC["Custom VPC (10.0.0.0/16)"]
        IGW["Internet Gateway (my-igw)"]
        subgraph PubSub["Public Subnet (10.0.1.0/24)"]
            NAT["NAT Gateway + Elastic IP"]
            PubRT["Public Route Table\n0.0.0.0/0 -> IGW"]
        end
        subgraph PrivSub["Private Subnet (10.0.2.0/24)"]
            EC2["Private EC2 Instance\n(No Public IP)"]
            PrivRT["Private Route Table\n0.0.0.0/0 -> NAT"]
        end
    end
    Internet <--> IGW
    IGW <--> NAT
    EC2 --> PrivRT
    PrivRT --> NAT
Repository Structure
File	Description
main.tf	Defines VPC, subnets, IGW, Elastic IP, NAT Gateway, route tables, security group, and private EC2 instance
variables.tf	Input variables (aws_region, instance_type)
outputs.tf	Outputs IDs and the private IP of the deployed resources
README.md	Project documentation and architecture diagram
How to Deploy with Terraform
Initialize Terraform:
terraform init
Preview the infrastructure:
terraform plan
Apply the configuration:
terraform apply
Test Outbound Internet Access:
Connect to private-ec2 using a Bastion Host in the public subnet (or AWS SSM Session Manager) and run:
ping -c 4 google.com
A response with 0% packet loss confirms outbound access via the NAT Gateway.
Clean Up Resources (to avoid charges):
terraform destroy
Author
Isha Bherde — @isha0315
3. Click **Commit changes...** → **Commit changes**.
*Verification:* When you view your repo page, the diagram renders visually and none of the sections are cut off.

---
