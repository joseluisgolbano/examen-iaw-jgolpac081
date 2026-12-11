#!/bin/bash

# En este script vamos a instalar lo que usaremos en el backend --> MySQL

# Importamos el archivo .env
source .env

set -e

# Comprobamos que la variable IP_BACK existe
: "${IP_BACK:?Error: IP_BACK no definida en .env}"

# Actualizamos los repositorios
apt update

# Actualizamos los paquetes
apt upgrade -y

# Instalamos MySQL Server
apt install mysql-server -y

# Modificamos el parametro bind-address para aceptar conexiones remotas
sed -i "s/^[[:space:]]*bind-address[[:space:]]*=.*/bind-address = $IP_BACK/" /etc/mysql/mysql.conf.d/mysqld.cnf

# Reiniciamos el servicio de MySQL
systemctl restart mysql
systemctl enable mysql