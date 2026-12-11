#!/bin/bash

set -e

source .env

# Instalamos las herramientas y extensiones necesarias
apt install -y git php-intl

# Comprobamos que los directorios NFS estan montados
mountpoint -q /var/www/html || exit 1
mountpoint -q /var/moodledata || exit 1

# Comprobamos que no existe una instalacion previa
if [ -f /var/www/html/config.php ]; then
    echo "Ya existe una instalacion de Moodle"
    exit 1
fi

# Descargamos Moodle 5.3
git clone --branch MOODLE_503_STABLE --depth 1 \
    https://github.com/moodle/moodle.git /var/www/html

# Le otorgamos permisos
chown -R www-data:www-data /var/www/html
chown -R www-data:www-data /var/moodledata

find /var/www/html -type d -exec chmod 755 {} +
find /var/www/html -type f -exec chmod 644 {} +

chmod -R 770 /var/moodledata

# Configuramos max_input_vars para PHP
for archivo in /etc/php/8.*/apache2/php.ini /etc/php/8.*/cli/php.ini; do
    if [ -f "$archivo" ]; then
        sed -i '/^[;[:space:]]*max_input_vars[[:space:]]*=/d' "$archivo"
        echo "max_input_vars = 5000" >> "$archivo"
    fi
done

# Activamos el modulo rewrite de Apache
a2enmod rewrite

# Reiniciamos Apache
systemctl restart apache2

# Instalamos Moodle
sudo -u www-data /usr/bin/php /var/www/html/admin/cli/install.php \
    --lang="es" \
    --wwwroot="$MOODLE_WWWROOT" \
    --dataroot="$MOODLE_DATAROOT" \
    --dbtype="$MOODLE_DB_TYPE" \
    --dbhost="$MOODLE_DB_HOST" \
    --dbname="$MOODLE_DB_NAME" \
    --dbuser="$MOODLE_DB_USER" \
    --dbpass="$MOODLE_DB_PASS" \
    --non-interactive \
    --agree-license \
    --adminuser="$MOODLE_ADMIN_USER" \
    --adminpass="$MOODLE_ADMIN_PASS" \
    --adminemail="$MOODLE_ADMIN_EMAIL" \
    --fullname="$MOODLE_FULLNAME" \
    --shortname="$MOODLE_SHORTNAME"

# Corregimos los permisos de creacion de directorios de Moodle
sed -i '/^\$CFG->directorypermissions[[:space:]]*=/c\$CFG->directorypermissions = 0770;' /var/www/html/config.php

# Configuramos Moodle para trabajar detras del Load Balancer
sed -i '/^\$CFG->admin[[:space:]]*=/a \
$CFG->reverseproxy = true;\n\
$CFG->sslproxy = true;' /var/www/html/config.php

# Limpiamos la cache de Moodle
sudo -u www-data /usr/bin/php /var/www/html/admin/cli/purge_caches.php

# Reiniciamos Apache
systemctl restart apache2

echo "Instalacion de Moodle finalizada"