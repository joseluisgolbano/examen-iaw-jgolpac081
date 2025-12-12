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