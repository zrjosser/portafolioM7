#!/usr/bin/env bash
set -euo pipefail

# Variables
ENV=${1:-dev}
TF_DIR="$(cd "$(dirname "$0")/../infra/terraform" && pwd)"
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
  echo "Uso: $0 [dev|prod]"
}

if [[ "${ENV}" != "dev" && "${ENV}" != "prod" ]]; then
  usage; exit 1;
fi

cd "$TF_DIR"

echo "===> Terraform init"
terraform init

echo "===> Terraform apply ($ENV)"
terraform apply -var-file="environments/${ENV}/terraform.tfvars" -auto-approve

EKS_NAME=$(terraform output -raw eks_cluster_name)
AWS_REGION=$(terraform output -raw aws_region)

echo "===> Actualizando kubeconfig"
aws eks update-kubeconfig --name "$EKS_NAME" --region "$AWS_REGION"

echo "===> Instalando metrics-server"
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

echo "===> Instalando NGINX Ingress Controller"
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml

echo "===> Aplicando manifests de Kubernetes"
kubectl apply -f "$PROJECT_ROOT/templates/k8s/configmap-pagos.yml"
kubectl apply -f "$PROJECT_ROOT/templates/k8s/deployment-usuarios.yaml"
kubectl apply -f "$PROJECT_ROOT/templates/k8s/deployment-pagos.yaml"
kubectl apply -f "$PROJECT_ROOT/templates/k8s/hpa.yaml"
kubectl apply -f "$PROJECT_ROOT/templates/k8s/ingress.yaml"

echo "===> Listo. Verifica el estado del cluster:"
kubectl get nodes -o wide
kubectl get deploy,svc,ingress -A
