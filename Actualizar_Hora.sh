#!/bin/bash

NTP_SERVER="10.0.0.1"
G='\033[0;32m'
R='\033[0;31m'
Y='\033[1;33m'
NC='\033[0m'

echo -e "${Y}>>> Comprobando cable mediante Ping...${NC}"

# 1. PING (2 intentos rápidos)
if ! ping -c 2 -i 0.5 -W 1 "$NTP_SERVER" > /dev/null 2>&1; then
    echo -e "${R}✗ ERROR: Sin conexión física. Revisa el cable. Abortando ejecucion...${NC}"
    exit 1
fi

echo -e "${G}✓ Enlace detectado. Se procede a intentar sincronizar de la fuente...${NC}"

# 2. FORZAR ACTUALIZACIÓN DE FUENTE
echo -e "Intentado sincronizar a traves de una rafaga Chrony..."
chronyc burst 4/4 > /dev/null

# Dejamos 2 segundos de tiempo para que la fuente cambie de '?' a '*'
echo -e "Dejando 4 segundos de espera para actualizar la fuente"
chronyc waitsync 4

# 3. CAPTURAR VARIACIÓN ANTES DEL SALTO
VARIACION=$(chronyc -n tracking | grep "Last offset" | awk '{print $4 " " $5}')

# 4. FORZAR EL SALTO (Makestep)
chronyc makestep > /dev/null

# 5. VERIFICACIÓN FINAL
LINEA_SOURCE=$(chronyc -n sources | grep "$NTP_SERVER")

echo -e "\n--- RESULTADO ---"
if [[ $LINEA_SOURCE == *"*"* ]]; then
    echo -e "Estado: ${G}Sincronizado (*)${NC}"
    echo -e "Variación realizada: ${Y}$VARIACION${NC}"
    echo -e "\n${G}✓ Reloj actualizado.${NC}"
else
    echo -e "Estado: ${R}Fuente no fiable tras sincronización.${NC}"
    echo -e "Línea: $LINEA_SOURCE"
    exit 1
fi
