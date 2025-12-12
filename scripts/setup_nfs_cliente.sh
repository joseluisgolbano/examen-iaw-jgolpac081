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

#
sed -i "/LABEL=UEFI/a $IP_PRIV_NFS:/var/www/html /var/www/html  nfs auto,nofail,noatime,nolock,intr,tcp,actimeo=1800 0 0" /etc/fstab

# 
mount $IP_PRIV_NFS:/var/www/html /var/www/html