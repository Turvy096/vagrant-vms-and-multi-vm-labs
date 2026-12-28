#!/usr/bin/env bash
set -euo pipefail

WP_PASS="${1:?WordPress database password is required}"
WP_HOST="${2:?WordPress client IP is required}"
BLOG_PASS="${3:?Blog database password is required}"
BLOG_HOST="${4:?Blog client IP is required}"

sql_escape() {
  printf '%s' "$1" | sed "s/'/''/g"
}

WP_PASS_SQL="$(sql_escape "$WP_PASS")"
BLOG_PASS_SQL="$(sql_escape "$BLOG_PASS")

dnf install -y mariadb-server

printf '[mysqld]\nbind-address=0.0.0.0\n' > /etc/my.cnf.d/zz-remote.cnf
systemctl enable mariadb
systemctl restart mariadb

mysql <<SQL
CREATE DATABASE IF NOT EXISTS wordpress;
CREATE USER IF NOT EXISTS 'wordpress'@'${WP_HOST}' IDENTIFIED BY '${WP_PASS_SQL}';
ALTER USER 'wordpress'@'${WP_HOST}' IDENTIFIED BY '${WP_PASS_SQL}';
GRANT ALL PRIVILEGES ON wordpress.* TO 'wordpress'@'${WP_HOST}';

CREATE DATABASE IF NOT EXISTS blog;
CREATE USER IF NOT EXISTS 'blog'@'${BLOG_HOST}' IDENTIFIED BY '${BLOG_PASS_SQL}';
ALTER USER 'blog'@'${BLOG_HOST}' IDENTIFIED BY '${BLOG_PASS_SQL}';
GRANT ALL PRIVILEGES ON blog.* TO 'blog'@'${BLOG_HOST}';
FLUSH PRIVILEGES;
SQL

if systemctl is-active --quiet firewalld; then
  firewall-cmd --permanent --add-service=mysql
  firewall-cmd --reload
fi
