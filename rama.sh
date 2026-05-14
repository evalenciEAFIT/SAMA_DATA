#!/bin/bash

# ==============================================================================
#  rama.sh — Script de Sincronización TOTAL (SAMA DATA)
#  Proyecto: SAMA DATA (API & DASHBOARD)
#  Repositorio: https://github.com/evalenciEAFIT/SAMA_DATA
# ==============================================================================

# Colores Premium
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuración
SOURCE_DIR="/home/edi/PROYECTOS/SAMA_DATA"
TARGET_DIR="/home/edi/SAMA_DATA_GIT"
GITHUB_REPO="https://github.com/evalenciEAFIT/SAMA_DATA.git"
BRANCH="main"

echo -e "${CYAN}🚀 Iniciando sincronización TOTAL para: ${YELLOW}SAMA DATA${NC}"

# 1. Preparar Directorio de Destino
if [ ! -d "$TARGET_DIR" ]; then
    echo -e "${BLUE}▶ Creando directorio de destino en $TARGET_DIR...${NC}"
    mkdir -p "$TARGET_DIR"
fi

# 2. Sincronización Completa
echo -e "${BLUE}▶ Sincronizando todos los archivos y datos...${NC}"
rsync -av --delete \
    --exclude='node_modules/' \
    --exclude='.git/' \
    --exclude='*.log' \
    --exclude='__pycache__/' \
    --exclude='.venv/' \
    --exclude='venv/' \
    --exclude='.DS_Store' \
    "$SOURCE_DIR/" "$TARGET_DIR/"

# 3. Inicialización/Configuración del Repositorio Git
cd "$TARGET_DIR" || exit

if [ ! -d ".git" ]; then
    echo -e "${BLUE}▶ Inicializando repositorio Git...${NC}"
    git init -b "$BRANCH"
fi

# Asegurar Remote Correcto
git remote remove origin 2>/dev/null
git remote add origin "$GITHUB_REPO"

# 4. .gitignore mejorado
echo -e "${BLUE}▶ Actualizando .gitignore para proteger credenciales...${NC}"
cat <<EOF > .gitignore
# Logs
*.log
*.out

# Variables de Entorno (¡IMPORTANTE NO SUBIRLAS A GITHUB!)
.env
API/.env
DASHBOARD/.env

# Binarios de Go y ejecutables
bin/
API/bin/
DASHBOARD/bin/
API/api
DASHBOARD/dashboard

# Dependencias locales
vendor/

# Archivos temporales o de sistema
.DS_Store
.idea/
.vscode/
*.swp
EOF

# 5. Operaciones de Git
echo -e "${BLUE}▶ Preparando commit...${NC}"
git add .

if git diff --cached --quiet; then
    echo -e "${YELLOW}ℹ No hay cambios nuevos en SAMA DATA para subir.${NC}"
else
    COMMIT_MSG="SAMA DATA Backup: $(date '+%Y-%m-%d %H:%M')"
    git commit -m "$COMMIT_MSG"
    echo -e "${GREEN}✓ Cambios comprometidos localmente.${NC}"
fi

# 6. Despliegue TOTAL a GitHub
echo -e "${BLUE}▶ Subiendo todo a GitHub (esto puede tardar por el tamaño)...${NC}"
# Usamos force para asegurar que el repositorio remoto refleje exactamente el estado local
if git push origin "$BRANCH" --force; then
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✓ RESPALDO SAMA DATA COMPLETADO EXITOSAMENTE                 ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
else
    echo -e "${RED}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║  ✗ ERROR AL SUBIR A GITHUB                                     ║${NC}"
    echo -e "${RED}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo -e "${YELLOW}Posibles causas:${NC}"
    echo -e " 1. El repositorio ${CYAN}${GITHUB_REPO}${NC} no ha sido creado aún."
    echo -e " 2. No tienes permisos de escritura en la organización evalenciEAFIT."
    echo -e " 3. Se requiere configuración de Token de Acceso Personal (PAT) o SSH."
    echo ""
    echo -e "${BLUE}💡 ACCIÓN SUGERIDA:${NC}"
    echo -e " Crea el repositorio en: ${CYAN}https://github.com/new${NC}"
    echo -e " Nombre: ${YELLOW}SAMA_DATA${NC}"
    echo -e " Propietario: ${YELLOW}evalenciEAFIT${NC}"
    exit 1
fi
