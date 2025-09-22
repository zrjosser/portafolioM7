variable "name" { type = string }
variable "domain_name" { type = string default = null }
variable "jwt_issuer" { type = string }
variable "jwt_audience" { type = list(string) }
