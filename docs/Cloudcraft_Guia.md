# Guía Cloudcraft y Estimación de Costos

Esta guía describe cómo construir el diagrama de arquitectura en Cloudcraft y obtener un costo mensual estimado.

## Pasos
1. Crear una nueva VPC: 2–3 AZ, subredes públicas y privadas.
2. Añadir `API Gateway` en zona pública.
3. Añadir `EKS` con 3 nodos en al menos 2 AZ; conectar a subredes privadas.
4. Añadir `ALB/Ingress` delante de los Services de EKS.
5. Incorporar `AWS Cloud Map` (Service Discovery) vinculado a servicios internos.
6. Añadir `SNS` y `SQS` y configurar la suscripción.
7. Bases de datos: `Aurora/MySQL` para Usuarios, `DynamoDB` para Pagos, `ElastiCache/Redis` para Cuentas.
8. Observabilidad: `CloudWatch Logs` y `X-Ray` opcional.
9. Etiquetar cada microservicio y subnet.
10. Usar la calculadora integrada para costos; exportar imagen o enlace compartible.

## Esquema Mermaid (alto nivel)
```mermaid
graph LR
  Client --> APIGW[API Gateway]
  APIGW --> ALB[ALB/Ingress]
  ALB --> EKS[EKS Cluster]
  EKS --> CM[Cloud Map]
  EKS --> SNS
  SNS --> SQS
  EKS --> RDS[(Aurora)]
  EKS --> DDB[(DynamoDB)]
  EKS --> REDIS[(ElastiCache)]
```

## Costos: tabla editable

| Recurso | Cantidad | Precio unitario | Total mensual (aprox.) |
|---|---:|---:|---:|
| API Gateway | | | |
| EKS Control Plane | 1 | | |
| Nodos EKS (t3.medium) | 3 | | |
| NAT Gateway | 1-2 | | |
| ALB | 1 | | |
| RDS/Aurora | 1 clúster | | |
| DynamoDB | | | |
| ElastiCache | 1 | | |
| SNS/SQS | | | |
| CloudWatch | | | |

Inserta aquí captura o enlace exportado desde Cloudcraft.
