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
