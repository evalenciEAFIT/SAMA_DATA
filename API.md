# SAMA_DATA API - Documentación Técnica y de Desarrollo

## 📄 Descripción General
La **SAMA_DATA API** es una interfaz de alto rendimiento diseñada para la gestión y consulta de datos de series temporales (TimeSeries) provenientes del ecosistema IoT de SAMA. Está construida sobre **Go** utilizando el framework **Fiber**, priorizando la velocidad y la escalabilidad.

## 🛠️ Stack Tecnológico
- **Lenguaje:** Go (Golang)
- **Framework Web:** [Gofiber/Fiber v2](https://gofiber.io/)
- **Documentación:** Swagger (Go-swag)
- **Base de Datos:** TimeSeries Database (TSDB Interface)
- **Arquitectura:** Clean Architecture (Handlers -> Services -> Repositories)

## 📁 Estructura del Proyecto
- `/cmd`: Punto de entrada de la aplicación.
- `/internal/config`: Gestión de variables de entorno y conexiones a base de datos.
- `/internal/handlers`: Lógica de transporte (HTTP), validación de entrada y parseo de parámetros.
- `/internal/service`: Lógica de negocio pura (independiente de la base de datos).
- `/internal/repository`: Capa de persistencia y consultas SQL/TSDB.
- `/internal/routes`: Definición de endpoints.
- `/docs`: Archivos de Swagger autogenerados.

## 🚀 Endpoints Principales
La API gestiona tres entidades fundamentales:
1. **Estaciones (Stations):** Metadatos de los puntos de recolección de datos.
2. **Variables:** Catálogo de sensores y magnitudes medidas (Temperatura, Humedad, etc.).
3. **Mediciones (Measurements):** El núcleo de datos históricos y en tiempo real.

Acceso a la documentación interactiva: `http://localhost:3000/swagger/index.html`

## 🔒 Seguridad
El acceso a la API está protegido mediante una **X-API-Key** que debe enviarse en las cabeceras de cada petición.
- **Header:** `X-API-Key`

## 📦 Despliegue
La aplicación está preparada para ser desplegada en contenedores (Docker) y servicios como Google Cloud Run.
- **Puerto:** configurable vía variable de entorno `PORT`.
- **Variables Críticas:**
  - `DB_URL`: Conexión a la base de datos.
  - `API_KEY`: Clave de seguridad para validación de clientes.

## 🛠️ Guía de Desarrollo
1. **Instalación:** `go mod tidy`
2. **Ejecución Local:** `go run main.go`
3. **Generar Swagger:** `swag init`
4. **Logs:** El sistema utiliza un middleware de logging para trazabilidad de peticiones en tiempo real.
