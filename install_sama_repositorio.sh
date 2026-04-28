#!/bin/bash
# install_sama_repositorio.sh - Script de instalación automatizada para sama_repositorio en Linux (Vía Docker)
set -e

echo "========================================================"
echo " Instalador SAMA REPOSITORIO (API & Dashboard) en Docker"
echo "========================================================"

# 1. Verificar e instalar Docker si no existe
if ! command -v docker &> /dev/null; then
    echo "[!] Docker no está instalado. Iniciando instalación de Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    rm get-docker.sh
    echo "[✔] Docker instalado correctamente."
else
    echo "[✔] Docker ya está instalado."
fi

# Verificar Docker Compose
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo "[!] Docker Compose no está instalado. Instalando plugin..."
    sudo apt-get update
    sudo apt-get install -y docker-compose-plugin
    echo "[✔] Docker Compose instalado."
else
    echo "[✔] Docker Compose ya está disponible."
fi

# 2. Configurar Direcciones IP
echo ""
echo "--- CONFIGURACIÓN DE RED E IPs ---"
echo "Para que el Dashboard (frontend) pueda comunicarse con la API desde el navegador de los usuarios,"
echo "necesitamos saber la IP pública o el dominio de ESTE nuevo servidor."
read -p "Ingrese la IP/Dominio del servidor (ej: 192.168.1.50 o midominio.com): " SERVER_IP

if [ ! -z "$SERVER_IP" ]; then
    echo "Configurando Dashboard para apuntar a la API en: http://$SERVER_IP:3000/api/v1"
    # Reemplazar la URL base de la API en el archivo .env del Dashboard
    sed -i "s|API_BASE_URL=.*|API_BASE_URL=http://$SERVER_IP:3000/api/v1|g" DASHBOARD/.env
fi

# Opción para cambiar la IP de la Base de Datos
DB_ACTUAL=$(grep DB_HOST API/.env | cut -d '=' -f2)
read -p "¿Desea actualizar la IP de la Base de Datos? (Actual: $DB_ACTUAL) [s/N]: " change_db
if [[ "$change_db" =~ ^[sS]$ ]]; then
    read -p "Ingrese la nueva IP de la Base de Datos: " DB_IP
    if [ ! -z "$DB_IP" ]; then
        sed -i "s|DB_HOST=.*|DB_HOST=$DB_IP|g" API/.env
        echo "[✔] IP de la base de datos actualizada."
    fi
fi

# 3. Generar docker-compose.yml maestro si no existe
echo ""
echo "--- GENERANDO CONFIGURACIÓN DOCKER ---"
cat <<EOF > docker-compose.yml
version: '3.8'

services:
  sama_repositorio_api:
    build: 
      context: ./API
      dockerfile: Dockerfile
    container_name: sama_repositorio_api
    restart: unless-stopped
    ports:
      - "3000:3000"
    env_file:
      - ./API/.env
    environment:
      - TZ=America/Bogota

  sama_repositorio_dashboard:
    build: 
      context: ./DASHBOARD
      dockerfile: Dockerfile
    container_name: sama_repositorio_dashboard
    restart: unless-stopped
    ports:
      - "4000:4000"
    env_file:
      - ./DASHBOARD/.env
    environment:
      - TZ=America/Bogota
    depends_on:
      - sama_repositorio_api
EOF

echo "[✔] Archivo docker-compose.yml maestro generado en la raíz."

# 4. Construir y levantar contenedores
echo ""
echo "--- CONSTRUYENDO Y LEVANTANDO CONTENEDORES ---"
echo "Como usamos Docker (imagen golang:alpine), NO necesitas instalar Go, paquetes o dependencias localmente."
echo "Todo se compilará de forma aislada. Esto puede tardar unos minutos..."

# Usar el comando correcto de docker compose
if docker compose version &> /dev/null; then
    docker compose -p sama_repositorio up -d --build
else
    docker-compose -p sama_repositorio up -d --build
fi

echo ""
echo "========================================================"
echo "    ¡Instalación y Despliegue Completados!              "
echo "========================================================"
echo " - La API está disponible en:       http://${SERVER_IP:-localhost}:3000"
echo " - El Dashboard está disponible en: http://${SERVER_IP:-localhost}:4000"
echo " "
echo "Para ver los logs en vivo usa:"
echo "   docker logs -f sama_repositorio_dashboard"
echo "   docker logs -f sama_repositorio_api"
echo "========================================================"
