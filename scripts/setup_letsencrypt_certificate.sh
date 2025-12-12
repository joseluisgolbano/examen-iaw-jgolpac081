#!/bin/bash
set -ex

#enlazamos con el fichero de variables de entorno
source .env

apt update
apt install snapd -y

# Realizamos la instalación y actualización de snapd.
snap install core
snap refresh core

# copiamos la plantilla del archivo de configuración de apache
#cp ../conf/000-default.conf /etc/nginx/sites-available/000-default.conf
# no es necesario, esto es para ngnix no para apache 

# Eliminamos si existiese alguna instalación previa de certbot con apt.
apt remove certbot -y

# Instalamos el cliente de Certbot con snapd.
snap install --classic certbot
ln -s /snap/bin/certbot /usr/bin/certbot || true

# con el comando sed sustituimos el dominio en el archivo de configuración de apache
sed -i "s/DOMAIN/$CERNOT_DOMINIO/" /etc/nginx/sites-available/loadbalancer.conf

# Recargamos nginx
systemctl reload nginx

# Obtener el certificado y configurar el servidor web Nginx.
# crear las variables de certbot en nuestro archivo .env
# tener en cuenta que debemos cambiar el archivo de configuración y ponerlo sin redirección
# poner el servername en nuestro archivo de configuración
certbot --nginx -m $CERNOT_EMAIL --agree-tos --no-eff-email -d $CERNOT_DOMINIO --non-interactive
