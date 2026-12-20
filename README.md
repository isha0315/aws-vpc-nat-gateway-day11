
```markdown
# AWS VPC with NAT Gateway & Private EC2 Instance (Day 11)

## 📌 Project Overview
This project demonstrates how to design and deploy a secure, custom networking architecture in **Amazon Web Services (AWS)**. It features a Virtual Private Cloud (VPC) divided into a **public subnet** and a **private subnet**. An EC2 instance launched inside the private subnet is completely isolated from inbound internet traffic, yet it can securely reach the internet for outbound requests (such as software updates or package installations) through a **NAT Gateway**.

---

## 🎯 Objectives
- Define a custom VPC CIDR block and create public and private subnets.
- Create and attach an **Internet Gateway (IGW)** to enable internet connectivity for public resources.
- Deploy a **NAT Gateway** with an Elastic IP inside the public subnet.
- Configure **Route Tables** to direct public and private subnet traffic appropriately.
- Launch an EC2 instance inside the private subnet without a public IP.
- Connect to the private instance and verify outbound internet connectivity.
- Clean up all billable resources (NAT Gateway, Elastic IP, EC2 instances) after testing.

---

## 🏗️ Architecture Components

| Resource | Name / Value | Purpose |
| :--- | :--- | :--- |
| **VPC** | `my-day11-vpc` (`10.0.0.0/16`) | Isolated virtual network environment in AWS |
| **Public Subnet** | `public-subnet` (`10.0.1.0/24`) | Hosts the NAT Gateway (and optional Bastion Host) |
| **Private Subnet** | `private-subnet` (`10.0.2.0/24`) | Hosts the isolated `private-ec2` instance |
| **Internet Gateway** | `my-igw` | Connects the VPC to the public internet |
| **NAT Gateway** | `my-nat-gateway` (with Elastic IP) | Enables outbound-only internet access for private subnet |
| **Public Route Table** | `public-rt` | Routes `0.0.0.0/0` → Internet Gateway (`my-igw`) |
| **Private Route Table** | `private-rt` | Routes `0.0.0.0/0` → NAT Gateway (`my-nat-gateway`) |
| **Private EC2** | `private-ec2` (`t2.micro` / `t3.micro`) | Test server with no public IPv4 address |

### Traffic Flow
```text
[Internet]
    │
    ▼
[Internet Gateway (my-igw)]
    │
    ▼
[Public Subnet (10.0.1.0/24)] ──► NAT Gateway (Elastic IP)
    ▲
    │  (Outbound traffic allowed, Inbound blocked)
[Private Subnet (10.0.2.0/24)] ──► EC2 Instance (private-ec2)
```

---

## 🛠️ Step-by-Step Implementation

### 1. Create the VPC and Subnets
1. Open the **AWS VPC Console** → **Your VPCs** → **Create VPC**.
2. Select **VPC only**, set the Name tag to `my-day11-vpc`, and set the IPv4 CIDR block to `10.0.0.0/16`.
3. Go to **Subnets** → **Create subnet** and select `my-day11-vpc`:
   - **Public Subnet:** Name `public-subnet`, CIDR block `10.0.1.0/24`.
   - **Private Subnet:** Name `private-subnet`, CIDR block `10.0.2.0/24`.

### 2. Create and Attach the Internet Gateway
1. Go to **Internet gateways** → **Create internet gateway** and name it `my-igw`.
2. Click **Actions** → **Attach to VPC**, select `my-day11-vpc`, and attach it.

### 3. Deploy the NAT Gateway & Configure Route Tables
1. Go to **NAT gateways** → **Create NAT gateway**:
   - **Name:** `my-nat-gateway`
   - **Subnet:** `public-subnet`
   - **Elastic IP allocation ID:** Click **Allocate Elastic IP**.
   - Wait until the status changes to **Available**.
2. Go to **Route tables** and create two route tables inside `my-day11-vpc`:
   - **`public-rt`**:
     - Add route: Destination `0.0.0.0/0` → Target **Internet Gateway** (`my-igw`).
     - Associate with `public-subnet`.
   - **`private-rt`**:
     - Add route: Destination `0.0.0.0/0` → Target **NAT Gateway** (`my-nat-gateway`).
     - Associate with `private-subnet`.

### 4. Launch Private EC2 Instance & Test Outbound Access
1. Go to **EC2** → **Launch instance**:
   - **Name:** `private-ec2`
   - **AMI:** Amazon Linux 2023
   - **Instance Type:** `t2.micro` (or `t3.micro`)
   - **VPC:** `my-day11-vpc` | **Subnet:** `private-subnet`
   - **Auto-assign public IP:** **Disable**
   - **Security Group:** Allow SSH (Port `22`) from `10.0.1.0/24` (public subnet).
2. Connect to `private-ec2` securely using either a **Bastion Host (Jump Server)** in the public subnet or **AWS Systems Manager (Session Manager)**.
   - *Via Bastion Host:*
     ```bash
     chmod 400 your-key.pem
     ssh -i your-key.pem ec2-user@<PRIVATE-IP-OF-PRIVATE-EC2>
     ```
3. Verify outbound internet connectivity from inside the private EC2 terminal:
   ```bash
   ping -c 4 google.com
   ```
   A successful response (`0% packet loss`) confirms that traffic is routing through the NAT Gateway to the internet.

---

## 📸 Screenshots
*(Update the file names below to match the screenshots you upload in your `images/` folder)*
- `images/1-vpc-subnets.png` – VPC and Public/Private Subnets configuration
- `images/2-igw-nat.png` – Internet Gateway and NAT Gateway status
- `images/3-route-tables.png` – Route tables for Public and Private subnets
- `images/4-ping-test.png` – Successful `ping -c 4 google.com` from Private EC2

---

## 🧹 Resource Cleanup (Cost Optimization)
Because NAT Gateways and Elastic IPs incur hourly charges, all resources were cleanly removed in the following order after verification:
1. Deleted the **NAT Gateway** (`my-nat-gateway`).
2. Released the associated **Elastic IP address**.
3. Terminated the **EC2 instances**.
4. Removed custom routes, disassociated subnets, and deleted custom **Route Tables**.
5. Detached and deleted the **Internet Gateway** (`my-igw`).
6. Deleted the **VPC** (`my-day11-vpc`).

---

## 🧠 Key Learnings
- Understanding the difference between **Public** and **Private** subnets via route table rules.
- How a **NAT Gateway** provides secure one-way (outbound-only) internet access to private resources.
- How to securely access private EC2 instances without assigning a public IP.
- Proper dependency order for deleting AWS VPC resources to avoid errors.

---

**Author:** Isha Bherde  
**GitHub:** [@isha0315](https://github.com/isha0315)
<img width="1910" height="1032" alt="3" src="https://github.com/user-attachments/assets/309d0128-73a4-4239-9468-4ed9d0397c7a" />
<img width="1915" height="1077" alt="1" src="https://github.com/user-attachments/assets/e337b018-7b82-482b-8418-313fe8994719" />
<img width="1917" height="872" alt="2" src="https://github.com/user-attachments/assets/6cfd5865-c9d3-4160-85b9-467b000edca1" />
<img width="1917" height="905" alt="4" src="https://github.com/user-attachments/assets/c73ccac7-d2c1-420c-bdaa-c445d0d18378" />
<img width="1917" height="901" alt="5" src="https://github.com/user-attachments/assets/f6d7a20e-44f1-4dcc-bcf8-69637d667f16" />



```
