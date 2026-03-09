# MLOps — EKS VPC Cluster

Інфраструктура для розгортання Kubernetes кластера (Amazon EKS) у власній VPC на AWS за допомогою Terraform.

---

## 📁 Структура проєкту

```
eks-vpc-cluster/
├── main.tf               # Кореневий модуль — з'єднує VPC та EKS
├── variables.tf          # Змінні кореневого модуля
├── outputs.tf            # Виходи кореневого модуля
├── terraform.tf          # Провайдер та версії
├── backend.tf            # Конфігурація backend для стану
├── ml_user_policy.json   # IAM політика для ml_user
│
├── vpc/                  # Модуль створення мережі
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tf
│   └── backend.tf
│
└── eks/                  # Модуль створення EKS кластера
    ├── main.tf
    ├── variables.tf
    ├── outputs.tf
    ├── terraform.tf
    └── backend.tf
```

---

## 🏗️ Архітектура

```
AWS Region: us-east-1
│
└── VPC (10.0.0.0/16)
    ├── Public Subnet 1  (10.0.1.0/24) — us-east-1a
    ├── Public Subnet 2  (10.0.3.0/24) — us-east-1b
    ├── Private Subnet 1 (10.0.2.0/24) — us-east-1a
    ├── Private Subnet 2 (10.0.4.0/24) — us-east-1b
    ├── Internet Gateway
    ├── NAT Gateway + Elastic IP
    └── EKS Cluster (eks-vpc-cluster)
        ├── Node Group: t3.small x2 (min: 1, max: 3, desired: 2)
        └── Add-ons: CoreDNS, kube-proxy, vpc-cni, eks-pod-identity-agent
```

---

## ⚙️ Конфігурація

### VPC модуль (`vpc/`)

| Змінна | За замовчуванням | Опис |
|---|---|---|
| `vpc_cidr` | `10.0.0.0/16` | CIDR блок VPC |
| `cluster_name` | `ml-ops-cluster` | Назва кластера (використовується для тегів) |
| `aws_region` | `us-east-1` | AWS регіон |
| `public_subnet_cidr` | `10.0.1.0/24` | CIDR першої публічної підмережі |
| `public_subnet_cidr_2` | `10.0.3.0/24` | CIDR другої публічної підмережі |
| `private_subnet_cidr` | `10.0.2.0/24` | CIDR першої приватної підмережі |
| `private_subnet_cidr_2` | `10.0.4.0/24` | CIDR другої приватної підмережі |
| `availability_zone` | `us-east-1a` | Перша зона доступності |
| `availability_zone_2` | `us-east-1b` | Друга зона доступності |

### EKS модуль (`eks/`)

| Змінна | За замовчуванням | Опис |
|---|---|---|
| `cluster_name` | `eks-vpc-cluster` | Назва EKS кластера |
| `cluster_version` | `1.32` | Версія Kubernetes |
| `aws_region` | `us-east-1` | AWS регіон |
| `vpc_id` | — | ID VPC (передається автоматично з VPC модуля) |
| `subnet_ids` | — | Список ID підмереж (передається автоматично) |

---

## ✅ Вимоги

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.14.0
- [AWS CLI](https://aws.amazon.com/cli/) >= 2.x
- AWS обліковий запис з правами IAM (див. нижче)
- Налаштований AWS профіль `default`

---

## 🚀 Розгортання

### 1. Налаштування AWS credentials

```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region name: us-east-1
# Default output format: json
```

### 2. Ініціалізація Terraform

```bash
cd eks-vpc-cluster
terraform init
```

### 3. Перевірка плану

```bash
terraform plan
```

### 4. Застосування

```bash
terraform apply
```

Підтвердіть введенням `yes`. Розгортання займає ~15–20 хвилин (переважно створення EKS кластера).

---

## 🗑️ Видалення інфраструктури

```bash
cd eks-vpc-cluster
terraform destroy
```

