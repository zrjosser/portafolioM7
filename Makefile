SHELL := /bin/zsh
AWS_REGION ?= us-east-1
ACCOUNT_ID := $(shell aws sts get-caller-identity --query Account --output text 2>/dev/null)
ECR_URI := $(ACCOUNT_ID).dkr.ecr.$(AWS_REGION).amazonaws.com

.PHONY: test build run docker-login docker-push-usuarios terraform-init terraform-apply kubeconfig apply-k8s

test:
	mvn -f services/usuarios/pom.xml -B -U clean verify

build:
	docker build -t ms-usuarios:1.0.0 -f templates/Dockerfile.template services/usuarios

run:
	mvn -f services/usuarios/pom.xml spring-boot:run

docker-login:
	aws ecr get-login-password --region $(AWS_REGION) | docker login --username AWS --password-stdin $(ECR_URI)

docker-push-usuarios: docker-login
	docker tag ms-usuarios:1.0.0 $(ECR_URI)/ms-usuarios:1.0.0
	docker push $(ECR_URI)/ms-usuarios:1.0.0

terraform-init:
	cd infra/terraform && terraform init

terraform-apply:
	cd infra/terraform && terraform apply -auto-approve -var-file=environments/dev/terraform.tfvars

kubeconfig:
	aws eks update-kubeconfig --name $$(cd infra/terraform && terraform output -raw eks_cluster_name) --region $(AWS_REGION)

apply-k8s:
	kubectl apply -f templates/k8s/configmap-pagos.yml
	kubectl apply -f templates/k8s/deployment-usuarios.yaml
	kubectl apply -f templates/k8s/deployment-pagos.yaml
	kubectl apply -f templates/k8s/hpa.yaml
	kubectl apply -f templates/k8s/ingress.yaml
