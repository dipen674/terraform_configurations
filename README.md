# ☁️ AWS High Availability & Auto-Scaling Architecture (Terraform)

![Terraform](https://img.shields.io/badge/Terraform-1.0+-purple?style=for-the-badge&logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-orange?style=for-the-badge&logo=amazon-aws)
![Docker](https://img.shields.io/badge/Docker-Container-blue?style=for-the-badge&logo=docker)
![Status](https://img.shields.io/badge/Status-Production%20Ready-green?style=for-the-badge)

A production-grade Infrastructure as Code (IaC) project that deploys a **fault-tolerant, self-healing web application** on AWS.

This project moves beyond basic scripting by utilizing **modular Terraform files**, **Remote State management (S3+DynamoDB)**, and **dynamic Auto-Scaling policies**.

---

## 🏗️ Architecture Features

* **⚡ Zero Downtime Deployment:** Application Load Balancer (ALB) distributes traffic across healthy instances.
* **📈 Smart Auto-Scaling:**
    * **Scale Out:** Adds servers when CPU > 70% (Handles traffic spikes).
    * **Scale In:** Removes servers when CPU < 20% (Saves money).
* **🔔 Real-Time Observability:** CloudWatch Alarms trigger SNS notifications to email operators instantly during scaling events.
* **🔒 Security First:** Strict Security Groups ensure EC2 instances are only accessible via the Load Balancer, not the public internet.

---

## 📂 Codebase Structure (The "Why")

I have modularized the infrastructure code to ensure maintainability and logical separation of concerns:

| File Name | 🎯 Core Responsibility |
| :--- | :--- |
| **`compute_and_loadbalancer.tf`** | **The Core Infrastructure.** Defines the "Muscle" of the app: Launch Templates, EC2 Target Groups, the Application Load Balancer, and the Auto Scaling Group (ASG). |
| **`networking.tf`** | **The Security Layer.** Manages the "Firewalls" (Security Groups) and fetches network data (VPC/Subnets) to ensure isolated and secure communication. |
| **`scaling_and_monitoring.tf`** | **The Brain.** Contains the intelligence logic: CloudWatch Alarms, Scaling Policies (Step Scaling), and SNS Notification topics. |
| **`provider.tf`** | **The Foundation.** Configures the AWS Provider and enforces team collaboration best practices using **S3 Backend** (State storage) and **DynamoDB** (State locking). |
| **`user_data.sh`** | **The Boot Script.** A Bash script that runs on instance launch to install Docker and deploy the containerized application. |
| **`outputs.tf`** | **The Results.** Prints crucial data after deployment (e.g., the Load Balancer URL and SNS Topic ARNs). |

---

## 🚀 How to Deploy

### Prerequisites
* Terraform installed.
* AWS CLI configured with credentials.
* change the `variables.tmp` to `variables.tf` and change the variables like ami id, key.

### Steps
1.  **Initialize the Project** (Download providers & configure Backend):
    ```bash
    terraform init
    ```

2.  **Review the Plan** (Dry-run):
    ```bash
    terraform plan
    ```

3.  **Apply Infrastructure**:
    ```bash
    terraform apply --auto-approve
    ```

4.  **Confirm Subscription**: Check your email (defined in `variables.tf`) and confirm the AWS SNS subscription to receive alerts.

---

## 🧪 Testing the "Self-Healing" Capabilities

To verify that the Auto-Scaling and CloudWatch Alarms are working:

1.  **SSH into a running instance:**
    ```bash
    ssh -i "your-key.pem" ubuntu@<instance-public-ip>
    ```
2.  **Install Stress Tool:**
    ```bash
    sudo apt update && sudo apt install stress -y
    ```
3.  **Simulate High Load (Spike CPU):**
    ```bash
    stress --cpu 4 --timeout 300s
    ```
4.  **Watch it happen:**
    * **CloudWatch:** Alarm state changes to `ALARM`.
    * **ASG:** A new instance is automatically launched.
    * **Email:** You receive a notification: *"Auto Scaling: Launching a new EC2 instance."*

---

## 📄 License
This project is open-source and intended for DevOps educational purposes.