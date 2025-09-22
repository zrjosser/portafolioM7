# MicroPay - Proyecto de Microservicios Orquestados

Fecha: 22/09/2025  
Autor: Equipo Tecnología MicroPay

---

## Portada
- Proyecto: Microservicios Orquestados en AWS (EKS)
- Unidad solicitante: Departamento de Tecnología MicroPay
- Objetivo: Diseñar e implementar una arquitectura basada en microservicios con alta disponibilidad, escalabilidad y resiliencia en la nube.
- Entorno: AWS Academy, Cloudcraft

---

## Resumen Ejecutivo
Este documento detalla el diseño, implementación y validación de una arquitectura de microservicios desplegada en Kubernetes (Amazon EKS), integrada mediante API Gateway con autenticación JWT, con Service Discovery en AWS Cloud Map, Circuit Breaker usando Resilience4j y mensajería asíncrona con SNS/SQS. Incluye diagramas, decisiones de diseño, costos estimados y evidencias de pruebas y TDD.

---

## Índice
1. Arquitectura General
2. Diseño de Microservicios y CRUD
3. Seguridad y API Gateway (JWT)
4. Service Discovery (Cloud Map)
5. Resiliencia: Circuit Breaker (Resilience4j)
6. Mensajería Asíncrona (SNS/SQS)
7. Orquestación en EKS y Autoscaling
8. Observabilidad y Monitoreo
9. Diagrama en Cloudcraft y Costos
10. Métricas, TDD y Cobertura
11. Conclusiones y Aprendizajes
12. Desarrollo por Lecciones (capturas)

---

## 1. Arquitectura General
### 1.1 Diagrama Lógico (Mermaid)
```mermaid
flowchart LR
  subgraph Client
    A[Web / Mobile]
  end
  A -->|HTTPS/JWT| APIGW[(API Gateway)]
  APIGW -->|/usuarios| U[MS Usuarios]
  APIGW -->|/pagos| P[MS Pagos]
  APIGW -->|/cuentas| C[MS Cuentas]
  APIGW -->|/notificaciones| N[MS Notificaciones]

  subgraph EKS[Amazon EKS]
    U -.Service Discovery.-> CM[(AWS Cloud Map)]
    P -.Service Discovery.-> CM
    C -.Service Discovery.-> CM
    N -.Service Discovery.-> CM
  end

  P -- Eventos Pago --> SNS[(SNS Topic)]
  SNS --> SQS[(SQS Queue)]
  SQS --> N

  U -->|DB| RDS[(Aurora/MySQL)]
  P -->|DB| DDB[(DynamoDB)]
  C -->|Cache| RDSH[(ElastiCache/Redis)]

  APIGW -.Ingress-> EKS
```

### 1.2 Decisiones de Diseño
- Despliegue en EKS multi-AZ (Auto Scaling Groups administrados por EKS Managed Node Groups).
- API Gateway como BFF y validador de JWT; delega en microservicios internos vía Ingress NGINX/ALB.
- Descubrimiento con Cloud Map para resolución de servicios internos.
- Resilience4j en MS Pagos para fallas de dependencias (p. ej., DynamoDB o Notificaciones).
- SNS/SQS desacopla Pagos de Notificaciones, asegurando entrega eventual.

---

## 2. Diseño de Microservicios y CRUD
Microservicios propuestos (4-5 CRUD mínimos):
- Usuarios: CRUD de usuarios (crear, leer, actualizar, eliminar). DB: Aurora/MySQL.
- Pagos: Crear pago, consultar estado, listar por usuario, cancelar. DB: DynamoDB.
- Cuentas: CRUD de cuentas/IBAN, saldo. Cache: Redis para lecturas frecuentes.
- Notificaciones: Envío de emails/SMS push asíncronos a partir de SQS.

```mermaid
classDiagram
  class Usuario {
    +id: UUID
    +nombre: String
    +email: String
  }
  class Pago {
    +id: UUID
    +usuarioId: UUID
    +monto: Decimal
    +estado: String
  }
  class Cuenta {
    +id: UUID
    +usuarioId: UUID
    +iban: String
    +saldo: Decimal
  }
```

---

## 3. Seguridad y API Gateway (JWT)
- JWT firmado (RS256). Validación en API Gateway mediante Lambda Authorizer o JWT Authorizer integrado.
- Propagación del `sub`/`scope` en cabeceras a microservicios.
- Roles mínimos de acceso por endpoint.

---

## 4. Service Discovery (Cloud Map)
- Registro dinámico de endpoints de servicios internos.
- Kube-dns + Cloud Map para discovery híbrido. Plantillas de anotaciones en Services.

---

## 5. Resiliencia: Circuit Breaker (Resilience4j)
- Configurado en MS Pagos con parámetros de tasa de error, ventana deslizante y tiempo de reapertura.
- Bulkhead + Retry para llamadas a Notificaciones.

---

## 6. Mensajería Asíncrona (SNS/SQS)
- MS Pagos publica eventos `PagoCreado` en SNS.
- SQS suscrito procesa mensajes idempotentes en MS Notificaciones.

---

## 7. Orquestación en EKS y Autoscaling
- Manifiestos de Deployments, Services, HPA y Ingress Controller.
- HPA basado en CPU y/o RPS (con metrics server). Mín. 3 nodos, 2 AZ.

```mermaid
graph TB
  subgraph EKS Cluster
    direction TB
    DS[(Deployment ms-usuarios)] --> SVCU[(Service ClusterIP usuarios)]
    DSP[(Deployment ms-pagos)] --> SVCP[(Service ClusterIP pagos)]
    DSC[(Deployment ms-cuentas)] --> SVCC[(Service ClusterIP cuentas)]
    DSN[(Deployment ms-notificaciones)] --> SVCN[(Service ClusterIP notificaciones)]
    ING[(Ingress Controller)] --> SVCU
    ING --> SVCP
    ING --> SVCC
    ING --> SVCN
  end
```

---

## 8. Observabilidad y Monitoreo
- Logs: CloudWatch Logs a través de Fluent Bit.
- Métricas: Prometheus + Grafana opcional, o CloudWatch Container Insights.
- Trazas: AWS X-Ray u OpenTelemetry.

---

## 9. Diagrama en Cloudcraft y Costos
Incluye VPC, subredes (públicas/privadas), NAT, API Gateway, EKS, RDS/DynamoDB, SNS/SQS, Cloud Map, ALB/Ingress, ElastiCache.

Tabla de costos estimados (a completar con Cloudcraft):

| Componente | Precio estimado mensual | Notas |
|---|---:|---|
| API Gateway | $ | Peticiones/mes |
| EKS (control plane + nodes) | $ | t3.medium x3 |
| RDS/DynamoDB | $ | Capacidad/IO |
| SNS/SQS | $ | Mensajes |
| ElastiCache | $ | Nodo cache |
| CloudWatch | $ | Logs y métricas |

Adjuntar imagen o enlace exportado desde Cloudcraft.

---

## 10. Métricas, TDD y Cobertura
- CRUDs: >=4
- Tests unitarios: 8–16
- Cobertura JaCoCo: >=80 %
- Ciclos TDD: >=12
- Refactorizaciones: 3–5
- Uso de Mockito: >=1 dependencia mockeada

Ver `docs/TDD_Evidencias.md` para detalle de evidencias y capturas.

### 10.1 Tabla de métricas cumplidas (rellenar)
| Métrica | Objetivo | Resultado | Evidencia |
|---|---:|---:|---|
| CRUD implementados | 4–5 | | Sección 2 + Capturas |
| Tests unitarios | 8–16 | | Reporte JUnit |
| Cobertura JaCoCo | >=80% | | Reporte JaCoCo |
| Ciclos TDD | >=12 | | `TDD_Evidencias.md` |
| Refactorizaciones | 3–5 | | `TDD_Evidencias.md` |
| Mockito | >=1 | | Pruebas de seguridad/mock |

---

## 11. Conclusiones y Aprendizajes
- EKS + patrones de resiliencia incrementan disponibilidad y tolerancia a fallos.
- API Gateway con JWT centraliza seguridad y reduce acoplamiento.
- Mensajería asíncrona desacopla procesos y mejora escalabilidad.
- TDD y cobertura guían el diseño y reducen regresiones.

---

## 12. Desarrollo por Lecciones (capturas)

### Lección 1 – Fundamentos de Microservicios y TDD
- Instalación: VS Code, JDK 17, JUnit 5, JaCoCo.
- Estructura inicial `src` y `test` para MS Usuarios.
- Repo Git iniciado y primer ciclo TDD (commit RED).
- Inserta aquí capturas de: estructura de proyecto, fallo RED, y configuración JaCoCo.

Diagrama de flujo TDD:
```mermaid
flowchart LR
  R[RED: Escribir prueba que falla] --> G[GREEN: Implementar mínimo]
  G --> F[REFACTOR: Mejorar diseño]
  F --> R
```

### Lección 2 – Patrones Arquitectónicos Clave
- API Gateway y autenticación JWT (authorizer JWT).
- Cloud Map para service discovery (anotaciones/registro dinámico).
- Circuit Breaker con Resilience4j en MS Pagos.
- Pruebas unitarias con Mockito para capa de seguridad.
- Inserta capturas de configuración de API Gateway, token JWT válido/expirado, y pruebas mockeadas.

### Lección 3 – Orquestación con Kubernetes (EKS)
- Dockerfile por microservicio y subida a ECR.
- Clúster EKS con `eksctl` (3 nodos, 2 AZ).
- YAML de Pods/Deployments/Services/HPA/Ingress.
- Métricas de CPU y evidencias de escalado automático (capturas de `kubectl` y/o dashboards).

### Lección 4 – Representación Cloud y Costos
- Diagrama final en Cloudcraft: VPC, subredes, API Gateway, EKS, DBs, SNS/SQS, Cloud Map.
- Etiquetado de microservicios y subnets.
- Cálculo de costos: captura del desglose y total mensual.
