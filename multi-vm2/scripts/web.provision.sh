#!/usr/bin/env bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y nginx

cat > /var/www/html/index.html <<'HTML'
<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><title>Lab home</title></head>
<body>
  <h1>Web server</h1>
  <p><a href="http://192.168.56.11">WordPress</a></p>
  <p><a href="http://192.168.56.14">Blog</a></p>
</body>
</html>
HTML

systemctl enable nginx
systemctl restart nginx
