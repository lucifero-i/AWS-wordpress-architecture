# High-Availability WordPress Architecture on AWS

A fault-tolerant, multi-Availability Zone (Multi-AZ) WordPress deployment engineered on AWS using Application Load Balancing, EC2 Auto Scaling, Amazon EFS for shared media storage, and Amazon Aurora MySQL for managed relational database persistence.

---

## Architecture Overview

```
                         [ Internet Users ]
                                 |
                                 v
                  [ Application Load Balancer ]
                      (Public Subnets, HTTP)
                                 |
                 +---------------+---------------+
                 |                               |
                 v                               v
      [ EC2 Auto Scaling Group ]      [ EC2 Auto Scaling Group ]
       (Protected Subnet - AZ1)        (Protected Subnet - AZ2)
         Apache + PHP + WP               Apache + PHP + WP
                 |                               |
        +--------+--------+             +--------+--------+
        |                 |             |                 |
        v                 v             v                 v
  [ Amazon EFS ]  [ Aurora MySQL ] [ Amazon EFS ]  [ Aurora MySQL ]
  (Shared Media)   (Writer - AZ1)  (Shared Media)   (Reader - AZ2)
```

---

## AWS Services & Components

| Layer | AWS Service | Configuration & Purpose |
| :--- | :--- | :--- |
| **Networking** | Amazon VPC | Isolated custom VPC spanning two Availability Zones with public and protected (private) subnets, NAT gateways, and layered security groups. |
| **Load Balancing** | Application Load Balancer (ALB) | Distributes incoming HTTP traffic across healthy EC2 targets and performs continuous health checks. |
| **Compute & Scaling** | EC2 Auto Scaling (`WP-ASG`) | Launches `t3.medium` Amazon Linux 2023 instances via a CloudFormation-provisioned Launch Template (`Min: 2, Desired: 2, Max: 4`) with target tracking scaling. |
| **Shared File Storage** | Amazon EFS | Network file system mounted across all EC2 instances (`wp-content/uploads`) so media files remain synchronized regardless of which instance serves the request. |
| **Database** | Amazon Aurora MySQL | Multi-AZ regional cluster (`Writer` + `Reader` instances) storing structured application state (`wp_posts`, users, options) in `WPDatabase`. |
| **Infrastructure as Code** | AWS CloudFormation | Automates Launch Template creation (`WPLaunchConfigStack`), injecting database endpoints, EFS IDs, and bootstrap user-data scripts. |
| **Security & Monitoring** | IAM, Security Groups, CloudWatch | Least-privilege IAM instance profiles (enabling SSM Session Manager without public SSH ports) and CloudWatch group metrics collection. |

---

## Key Engineering & Well-Architected Highlights

1. **Zero Single Point of Failure (Reliability):** Running EC2 instances across two Availability Zones behind an ALB with ELB health checks ensures automatic replacement of unhealthy instances without downtime.
2. **Stateless Compute Tier (Performance & Scalability):** Decoupling state into **Amazon Aurora MySQL** (structured data) and **Amazon EFS** (uploaded media/themes) allows the Auto Scaling group to scale horizontally from 2 to 4 instances seamlessly.
3. **Defense-in-Depth Network Isolation (Security):** Application servers, EFS mount targets, and Aurora database nodes reside in protected private subnets with strict security group chaining—accessible operationally via **AWS Systems Manager (SSM) Session Manager** with zero exposed SSH ports.
4. **Reproducible Provisioning (Operational Excellence):** Parameterized **CloudFormation** templates eliminate manual configuration drift across bootstrap deployments.

---

## Repository Structure

```text
aws-ha-wordpress-architecture/
├── README.md                                  # Architecture documentation & case study
├── cloudformation/
│   └── wp-launch-template.yaml                # Parameterized CloudFormation Launch Template
├── scripts/
│   ├── bootstrap-wordpress.sh                 # EC2 user-data setup script (Apache, PHP, EFS mount, WP CLI)
│   └── verify-persistence.sql                 # SQL queries verifying post persistence in Aurora MySQL
└── screenshots/
    └── README.md                              # Drop your AWS Console & WordPress screenshots here
```

---

## Verification & Testing Performed

- **Load Balancer & Health Checks:** Verified target registration in `myWPTargetGroup` and confirmed automatic failover/replacement behavior via ELB health checks.
- **Database Persistence (`Aurora MySQL`):** Published test posts via the WordPress admin dashboard and queried `WPDatabase.wp_posts` directly over SSM Session Manager to verify relational persistence.
- **Shared Storage Persistence (`Amazon EFS`):** Uploaded media assets through WordPress and verified cross-instance availability on the shared EFS mount point.
