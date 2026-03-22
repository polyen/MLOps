# MLOps — EKS VPC Cluster + ArgoCD

Інфраструктура для розгортання Kubernetes кластера (Amazon EKS) у власній VPC на AWS за допомогою Terraform, з автоматичним розгортанням ArgoCD як GitOps-інструменту.

---

## 📁 Структура проєкту

```
terraform/
├── main.tf               # Кореневий модуль — з'єднує VPC та EKS
├── variables.tf
├── outputs.tf
├── terraform.tf
├── backend.tf
│
├── vpc/                  # Модуль створення мережі
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tf
│   └── backend.tf
│
├── eks/                  # Модуль створення EKS кластера
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tf
│   └── backend.tf
│
└── argocd/               # Модуль розгортання ArgoCD (окремий стан)
    ├── main.tf
    ├── variables.tf
    ├── providers.tf
    ├── data.tf
    ├── outputs.tf
    ├── backend.tf
    └── values/
        └── argocd-values.yaml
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
        ├── Add-ons: CoreDNS, kube-proxy, vpc-cni, eks-pod-identity-agent
        └── ArgoCD (namespace: infra-tools)
```

---

## ✅ Вимоги

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5.0
- [AWS CLI](https://aws.amazon.com/cli/) >= 2.x
- [kubectl](https://kubernetes.io/docs/tasks/tools/)
- [Helm](https://helm.sh/docs/intro/install/) >= 3.x
- AWS обліковий запис з правами IAM
- Налаштований AWS профіль `default`

> **macOS:** перед запуском Terraform встановіть змінні середовища для TLS (або додайте їх у `~/.zshrc`):
> ```bash
> export SSL_CERT_FILE=/opt/homebrew/etc/ca-certificates/cert.pem
> export SSL_CERT_DIR=/opt/homebrew/etc/ca-certificates
> ```

---

## 🚀 Розгортання

### 1. Налаштування AWS credentials

```bash
aws configure
# AWS Access Key ID:     <your-key>
# AWS Secret Access Key: <your-secret>
# Default region name:   us-east-1
# Default output format: json
```

### 2. VPC + EKS — ініціалізація та розгортання

```bash
cd terraform/
terraform init
terraform plan
terraform apply
```

Підтвердіть введенням `yes`. Розгортання займає ~15–20 хвилин.

### 3. ArgoCD — ініціалізація та розгортання

ArgoCD розгортається як **окремий Terraform модуль** зі своїм станом:

```bash
cd terraform/argocd/
terraform apply -target=kubernetes_namespace.argo -target=helm_release.argo
terraform init
terraform plan
terraform apply
```

Підтвердіть введенням `yes`. Helm-реліз встановлюється ~1–2 хвилини.

---

## 🔍 Перевірка ArgoCD

### Оновити kubeconfig

```bash
aws eks update-kubeconfig --region us-east-1 --name eks-vpc-cluster
```

### Перевірити поди

```bash
kubectl get pods -n infra-tools
```
---

## 🖥️ Відкрити UI ArgoCD

### 1. Port-forward на локальний порт 8080

```bash
kubectl port-forward svc/argocd-server -n infra-tools 8080:80
```

Відкрийте браузер: **http://localhost:8080**

### 2. Отримати пароль адміністратора

```bash
kubectl get secret argocd-initial-admin-secret \
  -n infra-tools \
  -o jsonpath="{.data.password}" | base64 -d && echo
```

### 3. Логін

| Поле | Значення |
|------|----------|
| Username | `admin` |
| Password | вивід команди вище |

> **Альтернатива через CLI (argocd):**
> ```bash
> argocd login localhost:8080 --username admin --password <password> --insecure
> ```

---

## ✅ Перевірка деплою

### Перевірити ArgoCD Application

```bash
kubectl get applications -n infra-tools
```

### Перевірити стан синхронізації

```bash
kubectl describe application -n infra-tools
```

Очікуваний статус:
- `Health Status: Healthy`
- `Sync Status: Synced`

### Перевірити розгорнуті ресурси застосунку

```bash
# Замініть <app-namespace> на namespace вашого застосунку
kubectl get all -n <app-namespace>
```

### Через UI

У браузері на **http://localhost:8080** відкрийте картку застосунку — вона має бути зеленою (`Healthy / Synced`).

---

## 🗑️ Видалення інфраструктури

Видаляти у **зворотному** порядку:

```bash
# 1. Спочатку ArgoCD
cd terraform/argocd/
terraform destroy

# 2. Потім EKS + VPC
cd ../
terraform destroy
```

---

## 🔗 Корисні посилання

- 📦 **Git-репозиторій з `application.yaml`:** [https://github.com/polyen/MLArgo](https://github.com/polyen/MLArgo)
- 🧪 **mlops-experiments repo:** [https://github.com/polyen/mlops-experiments](https://github.com/polyen/mlops-experiments)
