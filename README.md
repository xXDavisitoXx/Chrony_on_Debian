<h1 align="center">
Chrony NTP Server & Client
</h1>

<p align="center">
  <img src="Images/Repository/Ntpdate-Cover.png" alt="Ntpdate-Cover" width="100%">
</p>

### Server

Refresh APT: 
```bash
sudo apt update
```

Install Chrony:
```bash
sudo apt install chrony
```

Start the service:
```bash
sudo systemctl start chrony
```

Check the service:
```bash
sudo systemctl status chrony
```

Enable the service:
```bash
sudo systemctl enable chrony
```

Configure Server:
 ```bash
nano /etc/chrony/chrony.conf
```
If you don't want to use or cannot use the Debian NTP, you can comment out the line "pool 2.debian.pool.ntp.org iburst" and add your own below it
 ```bash
# Welcome to the chrony configuration file. See chrony.conf(5) for more
# information about usable directives.

# Use Debian vendor zone.
#pool 2.debian.pool.ntp.org iburst
# YOU CAN USE IP OR DNS:
server 192.168.1.100
server pool.ntp.org

# Use time sources from DHCP.
sourcedir /run/chrony-dhcp

# Use NTP sources found in /etc/chrony/sources.d.
sourcedir /etc/chrony/sources.d

# This directive specifies the location of the file containing ID/key pairs for
# NTP authentication.
keyfile /etc/chrony/chrony.keys

# This directive specifies the file into which chronyd will store the rate
# information.
driftfile /var/lib/chrony/chrony.drift

# Save NTS keys and cookies.
ntsdumpdir /var/lib/chrony

# Uncomment the following line to turn logging on.
#log tracking measurements statistics

# Log files location.
logdir /var/log/chrony

# Stop bad estimates upsetting machine clock.
maxupdateskew 100.0

# This directive enables kernel synchronisation (every 11 minutes) of the
# real-time clock. Note that it can't be used along with the 'rtcfile' directive.
rtcsync

# Step the system clock instead of slewing it if the adjustment is larger than
# one second, but only in the first three clock updates.
makestep 1 3

# Get TAI-UTC offset and leap seconds from the system tz database.
# This directive must be commented out when using time sources serving
# leap-smeared time.
leapseclist /usr/share/zoneinfo/leap-seconds.list

# Include configuration files found in /etc/chrony/conf.d.
confdir /etc/chrony/conf.d
```

### Client:
Refresh APT: 
```bash
sudo apt update
```

Install Chrony:
```bash
sudo apt install chrony
```

Start the service:
```bash
sudo systemctl start chrony
```

Check the service:
```bash
sudo systemctl status chrony
```

Enable the service:
```bash
sudo systemctl enable chrony
```

Configure client: 
 ```bash
nano /etc/chrony/chrony.conf
```

You can force update time:
sudo chronyd -q 'server pool.ntp.org iburst'

If you don't want to use or cannot use the Debian NTP, you can comment out the line "pool 2.debian.pool.ntp.org iburst" and add your own below it
 ```bash
# Welcome to the chrony configuration file. See chrony.conf(5) for more
# information about usable directives.

# Use Debian vendor zone.
#pool 2.debian.pool.ntp.org iburst
# YOU CAN USE IP OR DNS:
server 192.168.1.100
```

Restart the service to apply:
```bash
sudo systemctl resstart chrony
```

Check time sources:
```bash
chronyc  -n sources
```

```bash
MS Name/IP address         Stratum Poll Reach LastRx Last sample
===============================================================================
^+ 94.143.139.219                2   9   377    48    -11ms[  -11ms] +/-   41ms
^* 162.159.200.1                 3   8   377   113  +1455us[+2848us] +/-   29ms
^+ 195.20.235.143                2   8   377   168  +3651us[+5033us] +/-   39ms
^+ 213.165.71.32                 2   8   377   246    +11ms[  +13ms] +/-   67ms
```

```bash
chronyc sources -v
```

```bash
  .-- Source mode  '^' = server, '=' = peer, '#' = local clock.
 / .- Source state '*' = current best, '+' = combined, '-' = not combined,
| /             'x' = may be in error, '~' = too variable, '?' = unusable.
||                                                 .- xxxx [ yyyy ] +/- zzzz
||      Reachability register (octal) -.           |  xxxx = adjusted offset,
||      Log2(Polling interval) --.      |          |  yyyy = measured offset,
||                                \     |          |  zzzz = estimated error.
||                                 |    |           \
MS Name/IP address         Stratum Poll Reach LastRx Last sample
===============================================================================
^+ time3.sebhosting.de           2   9   377   249    -11ms[  -11ms] +/-   41ms
^* time.cloudflare.com           3   8   377   314  +1455us[+2848us] +/-   29ms
^+ ip195-20-235-143.pbiaas.>     2   9   377   113  -9841us[-9841us] +/-   50ms
^+ ip213-165-71-32.pbiaas.c>     2   8   377   190  -3646us[-3646us] +/-   60ms
```

 ```bash
You can use this script to force update time:
```

```bash
#!/bin/bash

# Acepta el servidor por parámetro ($1) o usa 10.0.0.1 por defecto
NTP_SERVER="${1:-10.0.0.1}"

G='\033[0;32m'
R='\033[0;31m'
Y='\033[1;33m'
NC='\033[0m'

# 1. COMPROBAR PRIVILEGIOS
if [[ $EUID -ne 0 ]]; then
    echo -e "${R}✗ ERROR: Este script debe ejecutarse como root.${NC}"
    exit 1
fi

# 2. COMPROBAR SERVICIO CHRONYD
if ! systemctl is-active --quiet chronyd && ! pgrep -x "chronyd" > /dev/null; then
    echo -e "${R}✗ ERROR: El demonio chronyd no está corriendo.${NC}"
    exit 1
fi

echo -e "${Y}>>> Comprobando ruta hacia $NTP_SERVER...${NC}"

# 3. PING (2 intentos rápidos)
if ! ping -c 2 -i 0.5 -W 1 "$NTP_SERVER" > /dev/null 2>&1; then
    echo -e "${R}✗ ERROR: Sin conectividad de red con el servidor NTP. Abortando...${NC}"
    exit 1
fi

echo -e "${G}✓ Enlace detectado. Verificando fuente...${NC}"

# 4. FORZAR ACTUALIZACIÓN DE FUENTE
echo -e "Intentando sincronizar mediante ráfaga (burst)..."
# Apunta explícitamente a ese servidor (si falla, cae hacia el burst general)
chronyc burst 4/4 "$NTP_SERVER" > /dev/null 2>&1 || chronyc burst 4/4 > /dev/null

# waitsync N: espera N iteraciones a que se alcance el sincronismo, no N segundos.
echo -e "Esperando iteraciones de actualización de la fuente..."
chronyc waitsync 4 > /dev/null 2>&1

# 5. CAPTURAR VARIACIÓN ANTES DEL SALTO
VARIACION=$(chronyc -n tracking | awk -F': ' '/Last offset/ {print $2}' || echo "Desconocida")

# 6. FORZAR EL SALTO (Makestep)
chronyc makestep > /dev/null 2>&1

# 7. VERIFICACIÓN FINAL
LINEA_SOURCE=$(chronyc -n sources | grep "$NTP_SERVER")

echo -e "\n--- RESULTADO ---"
# ^* significa que es la fuente sincronizada principal. (^+ es un backup válido)
if echo "$LINEA_SOURCE" | grep -q "^\^\*"; then
    echo -e "Estado:           ${G}Sincronizado (*)${NC}"
    echo -e "Última variación: ${Y}$VARIACION${NC}"
    echo -e "\n${G}✓ Reloj actualizado correctamente.${NC}"
else
    echo -e "Estado: ${R}Fuente inestable o no principal tras sincronización.${NC}"
    echo -e "Línea reportada: $LINEA_SOURCE"
    exit 1
fi
   ```
