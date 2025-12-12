#!/bin/bash

set -ex

source .env

# descargamos la última versión de wp con wget 
rm -f /tmp/wp-cli.phar
wget https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -P /tmp

# le asignamos permisos de ejecucion
chmod +x /tmp/wp-cli.phar

# movemos el archivo descargado a /usr/local/bin/wp 
mv /tmp/wp-cli.phar /usr/local/bin/wp # lo renombramos a wp por comodidad a la hora de usarlo

# eliminamos instalaciones previas
rm -rf /var/www/html/* 

# descargamos el código fuente de WP donde indicamos su idioma, la ruta y que se ejecute con permisos root
wp core download --locale=es_ES --path=/var/www/html --allow-root

# creacion de archivo de configuracion
wp config create --dbname=$DB_NAME --dbuser=$DB_USER --dbpass=$DB_PASS --dbhost=$IP_MYSQL_BACK --path=/var/www/html --allow-root 

# instalacion de wordpress core 
wp core install --url=$CERNOT_DOMINIO --title="$WP_TITLE" --admin_user=$WP_ADMIN_USER --admin_password=$WP_ADMIN_PASSWORD --admin_email=$WP_ADMIN_EMAIL --path=/var/www/html --allow-root

# configuracion de los enlaces permamentes 
wp rewrite structure '/%postname%/' --path=/var/www/html --allow-root 

# instalamos un plugin 
wp plugin install wps-hide-login --activate --path=/var/www/html --allow-root 

#configuramos una url personalizada para el login
wp option update whl_page $WHL_PAGE_SEGURO --path=/var/www/html --allow-root 

# instalamos un tema
wp theme install astra --activate --path=/var/www/html --allow-root

#copiamos nuestro archivo .htaccess
cp ../htaccess/.htaccess /var/www/html

# modificar el propietario de los archivos a www-data
chown -R www-data:www-data /var/www/html