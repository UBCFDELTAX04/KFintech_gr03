# AWS Deployment Guide

This directory contains the Infrastructure-as-Code (IaC) templates for hosting the decoupled **Fund Manager Dashboard** on AWS in a highly available, secure, and production-ready configuration.

---

## 🏗️ Architecture Overview

- **Frontend**: Stored in Amazon S3 (configured for static website hosting) and globally distributed via Amazon CloudFront (CDN) over secure HTTPS.
- **Backend (API & WebSockets)**: Deployed as Docker containers on Amazon ECS Fargate (serverless compute) in private subnets, behind an internet-facing Application Load Balancer (ALB) that handles HTTP and WebSocket connections.
- **Database**: Amazon RDS PostgreSQL running in private subnets, completely isolated from the public internet and accessible only by the ECS tasks.
- **Networking**: Custom VPC spanning 2 Availability Zones, with public subnets for the load balancer, private subnets for the compute/database, and NAT Gateways for secure outbound traffic.

---

## 🚀 Step-by-Step Deployment Instructions

### Prerequisites
1. [AWS CLI](https://aws.amazon.com/cli/) installed and configured with Administrator credentials.
2. [Docker](https://www.docker.com/) installed and running locally.
3. Node.js and npm installed locally.

---

### Step 1: Provision AWS Core Infrastructure
Deploy the CloudFormation template to set up the VPC, subnets, RDS PostgreSQL, ECS Cluster, ALB, S3, and CloudFront.

Run the following command from the project root:
```bash
aws cloudformation deploy \
  --template-file aws/template.yaml \
  --stack-name production-fintech-dashboard \
  --parameter-overrides DbUsername=dbadmin DbPassword=YourStrongSecretPassword123 \
  --capabilities CAPABILITY_IAM
```
*Note: Replace `YourStrongSecretPassword123` with a strong password. This will configure your RDS PostgreSQL instance.*

Wait for the deployment to finish. It takes approximately 10-15 minutes because of the RDS and CloudFront resources. Once complete, retrieve the outputs:
```bash
aws cloudformation describe-stacks \
  --stack-name production-fintech-dashboard \
  --query "Stacks[0].Outputs"
```
Note down the **`AlbDnsName`** (backend address) and **`CloudFrontDnsName`** (frontend website address).

---

### Step 2: Build and Deploy the Backend Container

1. **Authenticate Docker with your AWS ECR Registry**:
   ```bash
   aws ecr get-login-password --region your-region | docker login --username AWS --password-stdin your-aws-account-id.dkr.ecr.your-region.amazonaws.com
   ```

2. **Create an Elastic Container Registry (ECR) repository**:
   ```bash
   aws ecr create-repository --repository-name fintech-backend
   ```

3. **Build the Docker Image**:
   Create a `Dockerfile` in `/backend`:
   ```dockerfile
   FROM node:18-alpine
   WORKDIR /usr/src/app
   COPY package*.json ./
   RUN npm install --production
   COPY . .
   EXPOSE 5000
   CMD ["node", "server.js"]
   ```

   Then build and tag the image:
   ```bash
   docker build -t fintech-backend:production ./backend
   docker tag fintech-backend:production your-aws-account-id.dkr.ecr.your-region.amazonaws.com/fintech-backend:production
   ```

4. **Push the Image to ECR**:
   ```bash
   docker push your-aws-account-id.dkr.ecr.your-region.amazonaws.com/fintech-backend:production
   ```

5. **Trigger an ECS Deployment**:
   Force ECS to pull the new image and start Fargate tasks:
   ```bash
   aws ecs update-service --cluster production-fintech-cluster --service production-backend-service --force-new-deployment
   ```

---

### Step 3: Compile and Deploy the React Frontend

1. **Configure Production API endpoints**:
   In the frontend, update your API client endpoints to point to your Load Balancer DNS name:
   Open `frontend/src/services/api/client.js` or configure Vite environment variables (`.env.production`):
   ```env
   VITE_API_URL=http://your-alb-dns-name
   VITE_WS_URL=ws://your-alb-dns-name
   ```

2. **Build the Production Bundle**:
   From the `/frontend` directory:
   ```bash
   npm run build
   ```
   This compiles your React, Chart.js, and CSS code into the static `/dist` directory.

3. **Deploy to S3**:
   Deploy the compiled static assets to the S3 hosting bucket:
   ```bash
   aws s3 sync frontend/dist/ s3://production-fintech-frontend-your-aws-account-id/ --delete
   ```

---

## 🔗 Verification

1. Open your browser and navigate to your **`CloudFrontDnsName`** (e.g., `https://dxxxxxxxxxx.cloudfront.net`).
2. You will see the **Transaction Analytics Dashboard** load instantly, fully pre-populated with historical data from the secure RDS PostgreSQL database.
3. After a few seconds, the live connection indicator at the bottom will pulse green, and you will see the heatmap cells flash and numbers increment in real-time as transactions occur!
