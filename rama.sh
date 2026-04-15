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
GITHUB_REPO="https://github.com/evalenciEAFIT/SAMA_DATA"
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

# 4. .gitignore
echo -e "${BLUE}▶ Actualizando .gitignore...${NC}"
cat <<EOF > .gitignore
node_modules/
*.log
__pycache__/
.venv/
venv/
.DS_Store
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

# 6. Despliegue a GitHub
echo -e "${BLUE}▶ Subiendo a GitHub...${NC}"
if git push origin "$BRANCH" --force; then
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✓ RESPALDO SAMA DATA COMPLETADO EXITOSAMENTE                 ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
else
    echo -e "${RED}✘ Error al subir a GitHub.${NC}"
    echo -e "${YELLOW}💡 Verifica que el repositorio remoto exista en evalenciEAFIT.${NC}"
    exit 1
fi
