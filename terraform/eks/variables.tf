
variable "cluster_name" {
  description = "The name of the EKS cluster"
  type        = string
  default     = "eks-vpc-cluster"
}

variable "cluster_version" {
  description = "The Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.32"
}


variable "aws_region" {
  description = "AWS region to deploy the VPC and EKS cluster"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "The VPC ID to deploy the EKS cluster into"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the EKS cluster"
  type        = list(string)
}
