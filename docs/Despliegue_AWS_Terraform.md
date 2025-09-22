# Guía de Despliegue en AWS con Terraform

Esta guía explica cómo aprovisionar la infraestructura (VPC, EKS, ECR, SNS/SQS, Cloud Map, API Gateway) y desplegar los microservicios en EKS.

## Prerrequisitos
- AWS CLI configurado (`aws configure`) o variables de entorno `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`.
- Terraform >= 1.6.
- kubectl y eksctl (opcional) instalados.
- Docker y Maven si vas a construir imágenes y servicios.

## Variables y credenciales
- Por defecto, el provider usa `var.aws_access_key` y `var.aws_secret_key` (puedes dejarlas `null` y usar las env vars de AWS o perfiles configurados en tu máquina).
- Edita `infra/terraform/environments/dev/terraform.tfvars` con nombre, región y parámetros JWT de Cognito.

## Aprovisionar infraestructura
```zsh
cd infra/terraform
terraform init
terraform apply -var-file="environments/dev/terraform.tfvars"
```
Outputs importantes:
- `eks_cluster_name`, `eks_cluster_endpoint`, `ecr_repos`.

## Configurar kubeconfig y métricas
```zsh
aws eks update-kubeconfig --name <eks_cluster_name> --region <region>
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

## Construir y subir imágenes a ECR
1) Inicia sesión en ECR:
```zsh
aws ecr get-login-password --region <region> \
| docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.<region>.amazonaws.com
```
2) Usuarios (ejemplo):
```zsh
docker build -t ms-usuarios:1.0.0 -f templates/Dockerfile.template services/usuarios

docker tag ms-usuarios:1.0.0 <AWS_ACCOUNT_ID>.dkr.ecr.<region>.amazonaws.com/ms-usuarios:1.0.0

docker push <AWS_ACCOUNT_ID>.dkr.ecr.<region>.amazonaws.com/ms-usuarios:1.0.0
```
3) Repite para `ms-pagos`, `ms-cuentas`, `ms-notificaciones`.

## Desplegar manifiestos de Kubernetes
```zsh
kubectl apply -f templates/k8s/configmap-pagos.yml
kubectl apply -f templates/k8s/deployment-usuarios.yaml
kubectl apply -f templates/k8s/deployment-pagos.yaml
kubectl apply -f templates/k8s/hpa.yaml
kubectl apply -f templates/k8s/ingress.yaml
```

## API Gateway y JWT
- El API HTTP y el Authorizer JWT se crean automáticamente por Terraform.
- Si `use_cognito=true` (default), Terraform crea un Cognito User Pool + App Client y configura el Authorizer con ese `issuer` y `audience`.
- Puedes importar tus rutas con OpenAPI (opcional) usando el script:
```zsh
AWS_REGION=us-east-1 ./scripts/import_openapi.sh templates/apigateway-openapi.yaml
```
Esto reusará el API creado y podrás crear un `stage` en el mismo script.

## Service Discovery (Cloud Map)
- Se define el namespace privado `svc.local`. Integra tu controlador de registro (por ejemplo, ExternalDNS con Cloud Map) o resuelve internamente con kube-dns.

## SNS/SQS
- Se crea un Topic `pagos` y una Queue `notificaciones` con suscripción. Asocia permisos IAM a los pods que publican/consumen.

## Troubleshooting
- `kubectl get events -A` y `kubectl describe` para diagnosticar pods/services.
- Revisa `target/site/jacoco` para cobertura.
- Asegúrate de usar tags de imagen con versión (no `latest`) y de reemplazar `<AWS_ACCOUNT_ID>` y `<region>` en tus manifests.
