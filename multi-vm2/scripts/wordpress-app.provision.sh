#!/usr/bin/env bash
set -euo pipefail

DB_NAME="${1:?Database name is required}"
DB_USER="${2:?Database user is required}"
DB_PASSWORD="${3:?Database password is required}"
DB_HOST="${4:?Database host is required}"

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y apache2 libapache2-mod-php mysql-client curl openssl \
  php php-bcmath php-curl php-imagick php-intl php-mbstring php-mysql php-xml php-zip

mkdir -p /srv/www
if [ ! -f /srv/www/wordpress/wp-config-sample.php ]; then
  curl -fsSL https://wordpress.org/latest.tar.gz | tar zx -C /srv/www
fi

cd /srv/www/wordpress
if [ ! -f wp-config.php ]; then
  cp wp-config-sample.php wp-config.php
  export DB_NAME DB_USER DB_PASSWORD DB_HOST
  php <<'PHP'
<?php
$config = file_get_contents('wp-config.php');
if ($config === false) {
    throw new RuntimeException('Unable to read wp-config.php');
}

$values = [
    'DB_NAME' => getenv('DB_NAME'),
    'DB_USER' => getenv('DB_USER'),
    'DB_PASSWORD' => getenv('DB_PASSWORD'),
    'DB_HOST' => getenv('DB_HOST'),
];

foreach ($values as $constant => $value) {
    $pattern = "/define\\(\\s*'".preg_quote($constant, '/')."'\\s*,\\s*'[^']*'\\s*\\);/";
    $replacement = 'define( \''.$constant.'\', '.var_export($value, true).' );';
    $updated = preg_replace($pattern, $replacement, $config, 1, $count);
    if ($updated === null || $count !== 1) {
        throw new RuntimeException('Unable to set '.$constant.' in wp-config.php');
    }
    $config = $updated;
}

foreach ([
    'AUTH_KEY', 
    'SECURE_AUTH_KEY', 
    'LOGGED_IN_KEY', 
    'NONCE_KEY',
    'AUTH_SALT', 
    'SECURE_AUTH_SALT', 
    'LOGGED_IN_SALT', 
    'NONCE_SALT'
    ] as $constant) 
    {
    $pattern = "/define\\(\\s*'".preg_quote($constant, '/')."'\\s*,\\s*'[^']*'\\s*\\);/";
    $replacement = 'define( \''.$constant.'\', '.var_export(bin2hex(random_bytes(32)), true).' );';
    $updated = preg_replace($pattern, $replacement, $config, 1, $count);
    if ($updated === null || $count !== 1) {
        throw new RuntimeException('Unable to generate '.$constant.' in wp-config.php');
    }
    $config = $updated;
}

if (file_put_contents('wp-config.php', $config) === false) {
    throw new RuntimeException('Unable to write wp-config.php');
}
PHP
fi

chown -R www-data:www-data /srv/www

cat > /etc/apache2/sites-available/wordpress.conf <<'VHOST'
<VirtualHost *:80>
    DocumentRoot /srv/www/wordpress
    <Directory /srv/www/wordpress>
        Options FollowSymLinks
        AllowOverride All
        DirectoryIndex index.php
        Require all granted
    </Directory>
    ErrorLog /wordpress_error.log
    CustomLog /wordpress_access.log combined
</VirtualHost>
VHOST

a2ensite wordpress.conf
a2enmod rewrite
a2dissite 000-default
systemctl enable apache2
systemctl restart apache2
