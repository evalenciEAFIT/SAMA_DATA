# SAMA_DATA DASHBOARD - Documentación Técnica y de Desarrollo

## 📄 Descripción General
El **SAMA_DATA DASHBOARD** es la interfaz visual geoespacial para el ecosistema SAMA. Permite a los usuarios finales visualizar, filtrar y descargar datos provenientes de la API de forma intuitiva, gestionando la seguridad de forma transparente.

## 🛠️ Stack Tecnológico
- **Lenguaje:** Go (Golang)
- **Framework Web:** [Gofiber/Fiber v2](https://gofiber.io/)
- **Moto de Plantillas:** HTML Templates (v2)
- **Frontend:** JavaScript (GeoJSON, Visualización de mapas), CSS (SAMA Style)

## 📁 Estructura del Proyecto
- `main.go`: Servidor web, proxy inverso y gestión de logs de descarga.
- `/views`: Plantillas HTML (index, manual, etc.).
- `/public`: Activos estáticos (JS, CSS, Imágenes).
- `downloads.log`: Registro de auditoría de descargas de datos.

## 🔄 Proxy y Seguridad
El Dashboard actúa como un **Proxy Inverso** para la API. Esto permite:
1. **Ocultar la Clave:** El navegador del usuario nunca conoce la `X-API-Key`.
2. **Evitar CORS:** Al servir la API bajo la misma ruta (`/proxy/api`), se eliminan problemas de permisos en el navegador.
3. **Eficiencia:** Utiliza `SendStream` para transmitir grandes archivos (CSV) desde la API al usuario sin saturar la memoria RAM del servidor de Dashboard.

## 📊 Trazabilidad (Logging)
Cada vez que un usuario realiza una descarga de datos, el Dashboard registra un objeto JSON en `downloads.log` con:
- Datos del usuario (Nombre, Institución, Propósito).
- Metadatos de la descarga (Estaciones, Filtros, Formato).
- Metadatos del sistema (IP, Navegador, OS, Timestamp).

## 📦 Despliegue
- **Puerto por defecto:** `4000` (configurable vía `PORT`).
- **Variables Críticas:**
  - `API_BASE_URL`: URL base de la SAMA_DATA API.
  - `API_KEY`: Clave secreta para autenticarse contra la API.

## 🛠️ Guía de Desarrollo
1. **Instalación:** `go mod tidy`
2. **Variables:** Configurar el archivo `.env` con la URL de la API.
3. **Ejecución Local:** `go run main.go`
4. **Vistas:** Las modificaciones visuales se realizan en `/views` y se refrescan automáticamente al reiniciar el servidor.
