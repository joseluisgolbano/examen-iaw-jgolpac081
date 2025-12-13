#!/bin/bash

set -ex

source .env

# instalamos unzip 
apt install unzip -y

# El examen nos pide descargar la version 4.5.0 de moodle
rm -f /tmp/v4.5.0.zip
wget https://github.com/moodle/moodle/archive/refs/tags/v4.5.0.zip -P /tmp

# descomprimimos el zip descargado en /var/www/html/moodle
unzip /tmp/v4.5.0.zip -d /tmp

# eliminamos instalaciones previas en /var/www/html 
# rm -rf /var/www/html/*
# rm -rf /var/moodledata/*

# creamos el directorio para moodledata
mkdir -p $MOODLE_DIR
mkdir -p $MOODLE_DATA_DIR

# movemos el moodle desde /tmp/moodle-4.5.0 a /var/www/html
mv -f /tmp/moodle-v4.5.0/* /var/www/html/moodle/

# le otorgamos permisos:
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html/
chown -R www-data:www-data /var/moodledata
chmod -R 775 /var/moodledata

# editamos el archivo de configuracion a 5000 vars para que no salten errores 
sed -i "s/;*max_input_vars = 1000/max_input_vars = 5000/" /etc/php/8.*/apache2/php.ini #Ponemos 8.* para evitar errores ya que la version de php era otra
sed -i "s/;*max_input_vars = 1000/max_input_vars = 5000/" /etc/php/8.*/cli/php.ini

a2enmod rewrite 
systemctl reload apache2

# instalamos moodle
sudo -u www-data /usr/bin/php $MOODLE_DIR/admin/cli/install.php \
    --lang="$MOODLE_LANG" \
    --wwwroot=$MOODLE_WWWROOT \
    --dataroot=$MOODLE_DATAROOT \
    --dbtype=$MOODLE_DB_TYPE \
    --dbhost=$MOODLE_DB_HOST \
    --dbname=$MOODLE_DB_NAME \
    --dbuser=$MOODLE_DB_USER \
    --dbpass=$MOODLE_DB_PASSWORD \
    --non-interactive \
    --agree-license \
    --adminuser=$MOODLE_ADMIN_USER \
    --adminpass=$MOODLE_ADMIN_PASSWORD \
    --adminemail=$MOODLE_ADMIN_EMAIL \
    --fullname="$MOODLE_FULLNAME" \
    --shortname="$MOODLE_SHORTNAME"

# Una vez instalado devemos configurar el archivo config.php 
# para indicar que estamos usasndo un proxy iniverso (load balancer)

sed -i "/\$CFG->admin/a \$CFG->reverseproxy=1;\n\$CFG->sslproxy=1;" /var/www/html/config.php