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



