# Examen IAW 1er Trimestre
# Objetivo
Realizar un despliegue a 3 niveles de moodle con 5 máquinas usando AWS. 1 balanceador de carga, 2 máquinas Front, 1 servidor NFS y una máquina backend.

# Estructura
```bash
ubuntu@ip-172-31-19-5:~/examen-iaw$ tree
.
├── README.md
├── conexion a mysql
│   ├── fornt1.png
│   └── front2.png
├── conf
│   ├── 000-default.conf
│   └── load-balancer.conf
├── htaccess
├── imagenes
│   ├── admin.png
│   ├── deploback.png
│   ├── iniciomoddle.png
│   ├── installback.png
│   ├── lamp-fron2.png
│   ├── lamp-front1.png
│   ├── letscry.png
│   ├── login.png
│   ├── loginadmin.png
│   ├── loginmoddle.png
│   ├── moddle.png
│   ├── nfs-server.png
│   ├── nfsclients.png
│   └── pruebas-moddle.png
├── imagenes mounts
│   ├── mount-front1.png
│   ├── mount-front2.png
│   └── nfs-server.png
├── imagenes_aws_posterior
│   ├── elasticas.png
│   ├── grupos-seguridad.png
│   └── instancias.png
├── imagenes_aws_previo
│   ├── elasticas.png
│   ├── grupos-seguridad.png
│   └── instancias.png
├── nfs
│   ├── exports
│   └── fstab-entry
└── scripts
    ├── deploy_backend.sh
    ├── deploy_moodle.sh
    ├── frontend-nfs-client.sh
    ├── install_lamp_backend.sh
    ├── install_lamp_frontend.sh
    ├── setup_letscrypt.sh
    ├── setup_load_balancer.sh
    └── setup_nfs_server.sh
```
# Direcciones IP de las máquinas usadas
```bash
backend 
    - priv: 172.31.19.5/20
    - pub: 3.215.0.100

front1:
    -priv: 172.31.26.110/20
    -pub: 100.48.129.189

front2:
    -priv: 172.31.21.140/20
    -pub: 13.219.211.48

loadbalancer:
    -priv: 172.31.24.98/20
    -pub:52.87.90.67

nfs_Server:
    -priv: 172.31.24.44/20
    -pub: 98.90.60.11
```


# Variables .env 
```bash
# MySQL 
PHPMYADMIN_APP_PASSWORD="password"

# IP privada Backend
IP_BACK="172.31.19.5" 

# IP privada Frontend 1
IP_FRONT1="172.31.26.110" 

# IP privada Frontend 2
IP_FRONT2="172.31.21.140"

# Wildcard para Frontend usuarios MySQL 
IP_MYSQL_FRONT="172.31.%" # Usado en deploy_wordpress_backend. Es una wildcard para la red, es menos seguro pero funciona. 

# ----------- Variables para HTACCESS STATS ------------
STATS_USERNAME="user"
STATS_PASSWORD="12345"

# ------------ Configuración para Dominio --------------
CERNOT_EMAIL="ticjosegolbano@gmail.com" 
CERNOT_DOMINIO="jgolbano-moodle.ddns.net"

# ------------ Instalación Moodle --------------
MOODLE_LANG="es_wp" 
MOODLE_DB_TYPE="mysqli" 
MOODLE_DB_NAME="moodle"
MOODLE_DB_USER="admin_moodle"
MOODLE_DB_PASS="12345"
MOODLE_DB_HOST="172.31.19.5" # BACKEND? 
MOODLE_WWWROOT="https://jgolbano-moodle.ddns.net" # Es moodle WWWROOT
MOODLE_DATAROOT="/var/moodledata" # DATAROOT
MOODLE_SUMMARY="Sitio Moodle de Jose Luis Golbano 2ºASIR"
#MOODLE_URL="https://jgolbano-moodle.ddns.net"

# ------------ Administrador Moodle --------------
MOODLE_ADMIN_USER="adminmoodle"
MOODLE_ADMIN_PASS="adminmoodle12345"
MOODLE_ADMIN_EMAIL="adminmoodle@example.com"
MOODLE_FULLNAME="Administrador Moodle" 
MOODLE_SHORTNAME="moodle"

# ------------ Configuración NFS_SERVER --------------
NFS_SERVER_IP="172.31.24.44" # IP privada del server 

FRONTEND_NETWORK="172.31.0.0/16" # necesario para la config de nfs 
```


# Directorio conf
Tendremos 2 archivos, `000-default.conf` y `loadbalancer.conf`  
## 000-default.conf
Activamos el AllowOverride ALL peara permitir el uso del .htaccess 
## loadbalancer.conf
Configuramos Nginx como proxy inverso y repartimos la carga de tráfico entre las 2 máquinas front.


# NFS 
Para configurar el nfs debemos hacer un script para el servidor y otro para los clientes.

## nfs_server.sh
Para el script del nfs_server haremos uso del archivo exports, que nos sirve para indicar las rutas de montura en la red que van a ser montadas `FRONTEND_NETWORK`
### exports
```bash
/var/www/html FRONTEND_NETWORK(rw,sync,no_root_squash,no_subtree_check)
/var/moodledata FRONTEND_NETWORK(rw,sync,no_subtree_check,no_root_squash)

```
```bash
#!/bin/bash

# Mostrar comandos que se van ejecutando
set -ex 

# Importamos el archivo de variables
source .env

# Actualizamos los repositorios
apt update

# Actualizamos los paquetes
apt upgrade -y

# Instalamos nfs
apt install nfs-kernel-server -y

# Creamos el directorio que vamos a compartir
mkdir -p /var/www/html
mkdir -p /var/moodledata

# Modificamos el propitario y el grupo del direcortorio
chown -R www-data:www-data /var/www/html
chown -R www-data:www-data /var/moodledata


# Copiamos el archivo de configuracion de NFS
cp ../nfs/exports /etc/exports

# Establecemos el rango que ip que podran montar nuestro directorio 
sed -i "s#FRONTEND_NETWORK#$FRONTEND_NETWORK#" /etc/exports

# Aplicamos exports
exportfs -ra

# Reiniciamos el servicio de NFS
systemctl restart nfs-kernel-server
systemctl enable nfs-kernel-server
```
## nfs_cliente.sh
Este script lo ejecutaremos en el cliente para establecer conexion con el servidor nfs
```bash
#!/bin/bash

# Mostrar comandos que se van ejecutando
set -ex 

# Importamos el archivo de variables
source .env

# Actualizamos los repositorios
apt update

# Actualizamos los paquetes
apt upgrade -y

# Instalamos el cliente NFS
apt install nfs-common -y

# Crear puntos de montaje
mkdir -p /var/www/html
mkdir -p /var/moodledata

#
sed -i "/LABEL=UEFI/a $NFS_SERVER_IP:/var/www/html /var/www/html  nfs auto,nofail,noatime,nolock,intr,tcp,actimeo=1800 0 0" /etc/fstab
sed -i "/LABEL=UEFI/a $NFS_SERVER_IP:/var/moodledata /var/moodledata  nfs auto,nofail,noatime,nolock,intr,tcp,actimeo=1800 0 0" /etc/fstab

#
systemctl daemon-reload

# 
mount $NFS_SERVER_IP:/var/www/html /var/www/html
mount $NFS_SERVER_IP:/var/moodledata /var/moodledata
```

# Front End
Para configurar los Frontend debemos hacer uso de los scripts `install_lamp_frontend` donde instalamos apache y php y `deploy_moodle_frontend` donde hacemos lanzamiento de la herramienta moodle. Hay que tener en cuenta que el deploy_moodle solo hay que lanzarlo en 1 de las 2 máquinas front que tenemos. 

## Install Lamp Frontend
```bash
#!/bin/bash

# En este script vamos a instalar lo que va en el frontend --> Apache y PHP

#importamos el archivo .env
source .env

set -ex #si hay algo roto el script te lo dice y se rompe 

#Actualizamos los repositorios
apt update 

#Actualizamos los paquetes
apt upgrade -y 

#Instalamos servidor web apache 2
apt install apache2 -y

#Habilitamos el módulo rewrite de apache 
a2enmod rewrite 

#Reiniciamos apache para que los cambios tengan efecto
systemctl restart apache2

# Copiamos el archivo de configuración personalizado de apache2
# cp ../conf/000-default.conf /etc/apache2/sites-available/000-default.conf

#Reinciamos el servicio de apache 
systemctl restart apache2 

#Instalamos php y las extensiones indicadas en el examen 
sudo apt install php libapache2-mod-php php-mysql php-xml php-mbstring php-curl php-zip php-gd php-intl php-soap -y

#Reiniciamos el servicio de apache
systemctl restart apache2 

#Copiamos archivo php a /var/www/html
# cp ../php/index.php /var/www/html/index.php

#Cambiamos el propietario del directorio /var/www/html a www-data
chown -R www-data:www-data /var/www/html

#Reiniciamos el servicio de apache
systemctl restart apache2 
```

## Deploy Moodle Frontend
```bash
#!/bin/bash

set -ex

source .env

# instalamos unzip 
apt install unzip -y

# El examen nos pide descargar la version 4.5.0 de moodle
rm -f /tmp/v4.5.0.zip
#wget https://github.com/moodle/moodle/archive/refs/tags/v4.5.0.zip -P /tmp
wget -O /tmp/moodle.zip https://github.com/moodle/moodle/archive/refs/tags/v4.5.0.zip # Con el comando -O podemos ponerle un nombre al archivo descargado, mejor para moverlo y para trabajar con él

# Realmente no es necesario porque ya creo estas carpetas en el script nfs_client.sh
#mkdir -p /var/www/html 
#mkdir -p /var/moodledata

# eliminamos instalaciones previas en /var/www/html 
rm -rf /var/www/html/*
rm -rf /var/moodledata/*

# descomprimimos el zip descargado en /var/www/html/moodle
unzip /tmp/moodle.zip -d /tmp

# movemos el moodle desde /tmp/moodle-4.5.0 a /var/www/html
mv /tmp/moodle-4.5.0/* /var/www/html/

# Limpiamos la carpeta temporal
rm -rf /tmp/moodle-4.5.0 /tmp/moodle.zip

# le otorgamos permisos:
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html/
chown -R www-data:www-data /var/moodledata
chmod -R 775 /var/moodledata

# editamos el archivo de configuracion a 5000 vars para que no salten errores 
sed -i "s/;*max_input_vars = 1000/max_input_vars = 5000/" /etc/php/8.*/apache2/php.ini #Ponemos 8.* para evitar errores ya que la version de php era otra
sed -i "s/;*max_input_vars = 1000/max_input_vars = 5000/" /etc/php/8.*/cli/php.ini

a2enmod rewrite 
systemctl restart apache2

# instalamos moodle
sudo -u www-data /usr/bin/php /var/www/html/admin/cli/install.php \
    --lang="$MOODLE_LANG" \
    --wwwroot=$MOODLE_WWWROOT \
    --dataroot=$MOODLE_DATAROOT \
    --dbtype=$MOODLE_DB_TYPE \
    --dbhost=$MOODLE_DB_HOST \
    --dbname=$MOODLE_DB_NAME \
    --dbuser=$MOODLE_DB_USER \
    --dbpass=$MOODLE_DB_PASS \
    --non-interactive \
    --agree-license \
    --adminuser=$MOODLE_ADMIN_USER \
    --adminpass=$MOODLE_ADMIN_PASS \
    --adminemail=$MOODLE_ADMIN_EMAIL \
    --fullname="$MOODLE_FULLNAME" \
    --shortname="$MOODLE_SHORTNAME"

# Una vez instalado devemos configurar el archivo config.php 
# para indicar que estamos usasndo un proxy iniverso (load balancer)

sed -i "/\$CFG->admin/a \
\$CFG->reverseproxy = 1;\n\
\$CFG->sslproxy = 1;\n\
\$CFG->wwwroot = 'https://jgolbano-moodle.ddns.net';" /var/www/html/config.php

# limpiar caché de moodle
sudo -u www-data php /var/www/html/admin/cli/purge_caches.php

# reiniciamos apache
systemctl restart apache2
```

# Backend
En la máquina backend haremos uso de `install_lamp_backend.sh` y de `deploy_moodle_backend.sh` para instalar mysql y crear la base de datos que hará uso de moodle
## LAMP Backend
```bash
#!/bin/bash

# En este script vamos a instalar lo que usaremos en el backend --> MySQL 

#importamos el archivo .env
source .env

set -ex #si hay algo roto el script te lo dice y se rompe 

#Actualizamos los repositorios
apt update 

#Actualizamos los paquetes
apt upgrade -y 

#instalamos mysql server
apt install mysql-server -y

#modificamos el parámetro bind-address para aceptar conexiones remotas
#con el parametro bind-adress hacemos que escuche en la IP privada cambiando 127.0.0.1 localhost por nuestra IP backend
sed -i "s/127.0.0.1/$IP_MYSQL_BACK/" /etc/mysql/mysql.conf.d/mysqld.cnf

#reiniciamos el servicio de MySQL
systemctl restart mysql
systemctl enable mysql
```

## Deploy Moodle Backend (BD)
```bash
#!/bin/bash

#Muestra todos los comandos que se van ejecutadno
set -ex

# Cargar variables
source .env

#creamos una base datos 
mysql -u root -e "DROP DATABASE IF EXISTS $MOODLE_DB_NAME;"
mysql -u root -e "CREATE DATABASE $MOODLE_DB_NAME;"

#creamos un usuario/contraseña para la base de datos
mysql -u root -e "DROP USER IF EXISTS '$MOODLE_DB_USER'@'$IP_MYSQL_FRONT';"
mysql -u root -e "CREATE USER '$MOODLE_DB_USER'@'$IP_MYSQL_FRONT' IDENTIFIED BY '$MOODLE_DB_PASS'"

#le damos privilegios
mysql -u root -e "GRANT ALL PRIVILEGES ON $MOODLE_DB_NAME.* TO '$MOODLE_DB_USER'@'$IP_MYSQL_FRONT';"
```

# Balanceador
Para el balanceador haremos uso de ngnix, necesitamos el domnio certificado por CERTBOT previamente. 

## loadbalancer.conf
```bash
#!/bin/bash

#Muestra todos los comandos que se van ejecutadno
set -ex

source .env

# Actualizamos los paquetes
apt update

# Instalamos el servidor web de nginx
apt install nginx -y

# Deshabilitamos el virtual host por defecto en el caso de que exista
if [ -f /etc/nginx/sites-enabled/default ]; then
    unlink /etc/nginx/sites-enabled/default
fi

# copiamos nuestra plantilla del archivo de configuración 
cp ../conf/loadbalancer.conf /etc/nginx/sites-available/loadbalancer.conf 

# Buscamos y reemplzamos los valores de las Ips de los frontales
sed -i "s/IP_FRONT1/$IP_FRONT1/" /etc/nginx/sites-available/loadbalancer.conf
sed -i "s/IP_FRONT2/$IP_FRONT2/" /etc/nginx/sites-available/loadbalancer.conf
sed -i "s/DOMAIN/$CERNOT_DOMINIO/" /etc/nginx/sites-available/loadbalancer.conf

# Habilitamos 
ln -sf /etc/nginx/sites-available/loadbalancer.conf /etc/nginx/sites-enabled/

# Reiniciamos el servicio
systemctl restart nginx

# Warning: The unit file, source configuration file or drop-ins of nginx.service changed on disk. Run 'systemctl daemon-reload' to reload units.
sudo systemctl daemon-reload
```

comando para ver errores de despliegue en ngnix loadbalancer  
`sudo nginx -t`

# Orden de despliegue de scripts
```bash
1: 
-**FRONT1**: install_lamp_frontend.sh
-**FRONT2**: install_lamp_frontend.sh

2: 
-**BALANCEADOR**: setup_load_balancer.sh 
#para comprobar que funciona en /var/www/html/index.html (en f1 y f2)
-**BALANCEADOR**: set_lets_encrypt.sh --> Dominio

3:
-**BACKEND**: install_lamp_backend.sh
-**BACKEND**: deploy_backend.sh

4: 
-**NFS SERVER**: setup_nfs_server.sh

5:
-**FRONT1**: setup_nfs_client.sh
-**FRONT2**: setup_nfs_client.sh

6:
FRONT1: deploy_frontend.sh 
```