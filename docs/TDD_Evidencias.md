# Evidencias de TDD, Pruebas y Refactorizaciones

Este documento centraliza las evidencias de TDD (RED-GREEN-REFACTOR), pruebas unitarias, uso de Mockito, cobertura JaCoCo y refactorizaciones realizadas.

## Resumen de métricas objetivo
- Pruebas unitarias: 8–16
- Cobertura JaCoCo: >= 80 %
- Ciclos TDD: >= 12
- Refactorizaciones: 3–5
- Mockito: >= 1 dependencia mockeada

## Registro de ciclos TDD
Formato sugerido para cada ciclo:
- RED: nombre de la prueba, descripción, error esperado, captura.
- GREEN: cambio mínimo para pasar, commit.
- REFACTOR: mejora del diseño manteniendo verdes las pruebas, commit.

Ejemplo de tabla (rellenar con tus commits y capturas):

| Ciclo | Servicio | Prueba | Estado RED | GREEN commit | REFACTOR commit | Notas |
|---:|---|---|---|---|---|---|
| 1 | usuarios | UsuarioService_deberiaCrearUsuario() | fallo de aserción | abc123 | abc124 | validación email |
| 2 | pagos | PagoService_deberiaCrearPago() | excepción | def111 | def112 | idempotencia |
| 3 | cuentas | CuentaService_deberiaActualizarSaldo() | fallo | ghi201 | ghi202 | extraer repositorio |
| ... | ... | ... | ... | ... | ... | ... |

## Pruebas unitarias y Mockito
- Framework: JUnit 5 + Mockito.
- Cobertura: JaCoCo (report HTML en `target/site/jacoco` o `build/reports/jacoco`).

Checklist por microservicio (completar):
- Usuarios: [ ] pruebas de servicio, [ ] controlador, [ ] repositorio (mock).
- Pagos: [ ] pruebas de servicio, [ ] controlador, [ ] integración con Resilience4j (mock externo).
- Cuentas: [ ] pruebas de servicio, [ ] controlador, [ ] cache Redis (mock).
- Notificaciones: [ ] consumidor SQS, [ ] idempotencia, [ ] reintentos.

## Refactorizaciones (3–5)
- R1: Extraer interfaz `NotificationClient` y mockear en pruebas.
- R2: Consolidar validación de JWT en un filtro reusable.
- R3: Ajustar límites de Resilience4j basados en métricas.
- R4 (opcional): Introducir DTOs para separar dominio de transporte.

## Capturas y evidencias
Inserta aquí capturas de:
- Pruebas fallidas (RED) y luego verdes (GREEN).
- Reporte de cobertura JaCoCo >= 80 %.
- Historial de commits mostrando los ciclos TDD.
