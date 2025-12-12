#!/bin/bash

#Muestra todos los comandos que se van ejecutadno
set -ex

# Cargar variables
source .env

#creamos una base datos 
mysql -u root -e "DROP DATABASE IF EXISTS $DB_NAME;"
mysql -u root -e "CREATE DATABASE $DB_NAME;"

#creamos un usuario/contraseña para la base de datos
mysql -u root -e "DROP USER IF EXISTS '$DB_USER'@'$IP_MYSQL_FRONT';"
mysql -u root -e "CREATE USER '$DB_USER'@'$IP_MYSQL_FRONT' IDENTIFIED BY '$DB_PASS'"

#le damos privilegios
mysql -u root -e "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'$IP_MYSQL_FRONT';"