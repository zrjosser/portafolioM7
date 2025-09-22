variable "name" { type = string default = "micropay" }
variable "aws_region" { type = string default = "us-east-1" }
variable "use_cognito" { type = bool default = true }

# Variables de credenciales (puedes usar env vars AWS_ACCESS_KEY_ID/AWS_SECRET_ACCESS_KEY en su lugar)
variable "aws_access_key" { type = string, sensitive = true, default = null }
variable "aws_secret_key" { type = string, sensitive = true, default = null }

variable "vpc_cidr" { type = string default = "10.0.0.0/16" }
variable "azs" { type = list(string) default = ["us-east-1a", "us-east-1b"] }
variable "eks_version" { type = string default = "1.29" }
variable "ecr_repos" { type = list(string) default = ["ms-usuarios", "ms-pagos", "ms-cuentas", "ms-notificaciones"] }

variable "apigw_domain_name" { type = string default = null }
variable "jwt_issuer" { type = string default = null }
variable "jwt_audience" { type = list(string) default = [] }
