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

#encendemos msysql server
systemctl start mysql
systemctl restart mysql

#modificamos el parámetro bind-address para aceptar conexiones remotas
#con el parametro bind-adress hacemos que escuche en la IP privada cambiando 127.0.0.1 localhost por nuestra IP backend
sed -i "s/^bind-address.*/bind-address = $IP_MYSQL_BACK/" /etc/mysql/mysql.conf.d/mysqld.cnf

#reiniciamos el servicio de MySQL
systemctl restart mysql
systemctl enable mysql

#creamos una base datos de ejemplo
#mysql -u root -e "DROP DATABASE IF EXISTS $DB_NAME;"
#mysql -u root -e "CREATE DATABASE $DB_NAME;"

#creamos un usuario/contraseña para la base de datos
#El usuario se va a conectar desde el frontend, por lo que debemos especificarlo. 
#mysql -u root -e "DROP USER IF EXISTS '$DB_USER'@'$IP_MYSQL_FRONT';"
#mysql -u root -e "CREATE USER '$DB_USER'@'$IP_MYSQL_FRONT' IDENTIFIED BY '$DB_PASS'"

#le damos privilegios
#mysql -u root -e "GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'$IP_MYSQL_FRONT';"