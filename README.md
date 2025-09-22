# Proyecto: Microservicios Orquestados (MicroPay)

Este repositorio contiene los entregables en formato Markdown, diagramas Mermaid y plantillas de despliegue para una arquitectura de microservicios orquestada en AWS (EKS), con API Gateway, JWT, Service Discovery (Cloud Map), Circuit Breaker (Resilience4j) y mensajería SNS/SQS.

## Estructura
- `docs/Informe_Proyecto_Microservicios.md`: Informe principal con portada, diseño, diagramas, métricas y costos.
- `docs/TDD_Evidencias.md`: Evidencias de TDD, pruebas unitarias, Mockito, JaCoCo y refactorizaciones.
- `docs/Cloudcraft_Guia.md`: Guía para diagrama en Cloudcraft y estimación de costos.
- `docs/Presentacion.md`: Guion para presentación breve.
- `templates/`: Plantillas de despliegue (eksctl, Kubernetes, API Gateway OpenAPI, Dockerfile y Resilience4j).

## Cómo usar
1) Personaliza los archivos en `docs/` con tus capturas, resultados y enlaces (Cloudcraft, JaCoCo, etc.).
2) Exporta a Word: abre el Markdown en VS Code y usa la extensión de exportación a docx o copia en Word.
3) Despliegue de ejemplo (referencia):
   - Crea el clúster: `eksctl create cluster -f templates/eksctl-cluster.yaml`
   - Aplica manifiestos: `kubectl apply -f templates/k8s/`
   - Sube imágenes a ECR siguiendo tu pipeline (usa `templates/Dockerfile.template`).
   - Configura API Gateway usando `templates/apigateway-openapi.yaml` como base.

Nota: Los archivos son plantillas base para acelerar el trabajo; ajusta nombres, cuentas, regiones, y seguridad según tu entorno.
