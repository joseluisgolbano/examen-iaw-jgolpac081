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