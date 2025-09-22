resource "aws_service_discovery_private_dns_namespace" "ns" {
  name        = "svc.local"
  description = "Namespace para service discovery"
  vpc         = var.vpc_id
}

output "namespace_id" { value = aws_service_discovery_private_dns_namespace.ns.id }
