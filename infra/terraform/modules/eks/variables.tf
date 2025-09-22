variable "name" { type = string }
variable "cluster_version" { type = string }
variable "subnet_ids_private" { type = list(string) }
variable "subnet_ids_public" { type = list(string) }
