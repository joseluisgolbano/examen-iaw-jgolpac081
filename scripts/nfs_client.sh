#!/bin/bash

# Mostrar comandos ejecutados
set -ex

# Cargar variables del entorno
source .env

# Actualizamos sistema
apt update
apt upgrade -y

# Instalamos servidor NFS
apt install -y nfs-kernel-server

# Directorio compartido para los frontales
mkdir -p /var/www/html

# Asignamos permisos apropiados para WordPress
# WordPress necesita escribir aquí
chown -R www-data:www-data /var/www/html
chmod -R 775 /var/www/html

# Crear o sobrescribir /etc/exports
cat <<EOF > /etc/exports
/var/www/html  ${FRONTEND_NETWORK}(rw,sync,no_subtree_check,no_root_squash)
EOF

# Aplicar configuración NFS
exportfs -ra

# Reiniciar servicio NFS
systemctl restart nfs-kernel-server

echo "Servidor NFS configurado correctamente."
