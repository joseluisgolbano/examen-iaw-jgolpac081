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
