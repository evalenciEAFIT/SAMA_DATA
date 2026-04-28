# SAMA Repositorio - Guía de Instalación y Pruebas

Esta guía detalla el proceso para instalar, verificar y probar el funcionamiento de la **API** y el **Dashboard** del ecosistema SAMA en un entorno de servidor Linux.

---

## 0. Descargar el Proyecto desde GitHub

Antes de comenzar la instalación en un servidor nuevo, debes obtener el código fuente. Ejecuta estos comandos en tu terminal de Linux:

```bash
# 1. Clona el repositorio (si es privado te pedirá tu usuario de GitHub y tu Token de acceso)
git clone https://github.com/evalenciEAFIT/SAMA_DATA.git

# 2. Ingresa a la carpeta descargada
cd SAMA_DATA
```

---

## 1. Instalación (Despliegue)

El proceso de instalación ha sido completamente automatizado mediante Docker. El script se encarga de instalar dependencias del sistema operativo (Docker/Compose), compilar el código Go y levantar los servicios sin requerir configuración manual compleja.

### Pasos:
1. Ubícate en la raíz del proyecto (donde se encuentra el script) dentro de tu servidor Linux:
   ```bash
   cd /ruta/hacia/SAMA_DATA
   ```
2. Ejecuta el script instalador interactivo:
   ```bash
   sudo ./install_sama_repositorio.sh
   ```
3. **Responde a la configuración de red durante la instalación:**
   * **IP o Dominio del servidor:** El script te solicitará ingresar la IP pública o el nombre de dominio donde estás realizando la instalación (ej. `192.168.1.100` o `sama.midominio.com`). Esto es **crucial**, ya que inyectará esta ruta en el Dashboard para que sepa cómo conectarse a la API desde el navegador del usuario final.
   * **IP de la Base de Datos:** Te informará a qué IP de Base de Datos está apuntando actualmente la API. Si la BD migró, puedes actualizarla ingresando `s` y la nueva dirección.

---

## 2. Verificación de la Instalación

Una vez el script muestre el mensaje de *¡Instalación y Despliegue Completados!*, debes comprobar que los servicios estén ejecutándose correctamente en el fondo.

### A. Verificar el estado de los contenedores Docker
Ejecuta el siguiente comando para listar los servicios:
```bash
docker ps
```
**Resultado esperado:**
Deberías ver dos contenedores con el estado `Up` (corriendo):
* `sama_repositorio_dashboard` exponiendo el puerto `0.0.0.0:4000->4000/tcp`
* `sama_repositorio_api` exponiendo el puerto `0.0.0.0:3000->3000/tcp`

### B. Revisar los Logs de inicialización
Es importante validar que la API haya logrado conectar con la base de datos (PostgreSQL/TimescaleDB) y que no existan errores de compilación.

```bash
# Ver los registros de la API:
docker logs -f sama_repositorio_api

# Ver los registros del Dashboard:
docker logs -f sama_repositorio_dashboard
```
*Nota: Presiona `Ctrl + C` para salir del visor de logs.*

---

## 3. Pruebas Funcionales (Testing)

Finalmente, debes confirmar que las capas interactúan bien entre sí.

### Prueba 1: Salud de la API (Backend)
Verifica que la API responde a nivel HTTP y entrega datos desde la BD. Abre en el navegador (o mediante `curl` en la terminal) las siguientes rutas, reemplazando `<TU_IP>` por la IP de tu servidor:

* **Listado de Variables:** `http://<TU_IP>:3000/api/v1/variables`
* **Listado de Estaciones:** `http://<TU_IP>:3000/api/v1/stations`
  
*(El resultado debe ser un texto en formato JSON sin errores de "connection refused").*

### Prueba 2: Salud del Dashboard (Frontend)
1. Entra a la interfaz de usuario desde un navegador web:
   **`http://<TU_IP>:4000`**
2. **Validación visual:** La página web del Dashboard debe cargar todos los estilos CSS y la estructura general sin romperse.
3. **Validación de comunicación:** Interactúa con los filtros de la página (por ejemplo, buscar mediciones). Abre las **Herramientas de Desarrollador del navegador (tecla F12)**, dirígete a la pestaña de `Red` (Network) o `Consola` y asegúrate de que las peticiones hacia la API (`http://<TU_IP>:3000/api/v1/...`) se están completando exitosamente con un código HTTP `200 OK`.
