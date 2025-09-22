# Microservicio Usuarios

Java 17 + Spring Boot 3.3.2

## Ejecutar local
```zsh
mvn spring-boot:run -f services/usuarios/pom.xml
```

## Ejecutar pruebas y reporte JaCoCo
```zsh
mvn -f services/usuarios/pom.xml clean test
open services/usuarios/target/site/jacoco/index.html
```

## Empaquetar JAR
```zsh
mvn -f services/usuarios/pom.xml -DskipTests package
```

## Construir imagen Docker (ajusta nombre)
```zsh
docker build -t ms-usuarios:1.0.0 -f ../../templates/Dockerfile.template .
```
