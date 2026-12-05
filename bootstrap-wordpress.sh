#!/bin/bash
# Bootstrap script executed via EC2 UserData to configure Apache, PHP, EFS, and WordPress
set -e

EFS_ID="<YOUR_EFS_FILESYSTEM_ID>"
DB_NAME="WPDatabase"
DB_USER="admin"
DB_PASS="<YOUR_DB_PASSWORD>"
DB_HOST="<YOUR_AURORA_CLUSTER_ENDPOINT>"

dnf update -y
dnf install -y httpd php php-mysqlnd amazon-efs-utils mariadb105 wget
systemctl enable --now httpd

# Mount Amazon EFS for shared persistent storage across AZs
mkdir -p /var/www/html
echo "${EFS_ID}:/ /var/www/html efs _netdev,tls 0 0" >> /etc/fstab
mount -a

# Initialize WordPress on first boot (skipped by subsequent instances sharing EFS)
if [ ! -f /var/www/html/wp-config.php ]; then
  cd /tmp
  wget -q https://wordpress.org/latest.tar.gz
  tar -xzf latest.tar.gz
  cp -rn wordpress/* /var/www/html/
  cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php
  sed -i "s/database_name_here/${DB_NAME}/g" /var/www/html/wp-config.php
  sed -i "s/username_here/${DB_USER}/g" /var/www/html/wp-config.php
  sed -i "s/password_here/${DB_PASS}/g" /var/www/html/wp-config.php
  sed -i "s/localhost/${DB_HOST}/g" /var/www/html/wp-config.php
  chown -R apache:apache /var/www/html
fi

systemctl restart httpd
