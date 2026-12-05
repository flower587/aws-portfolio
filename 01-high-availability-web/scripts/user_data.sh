#!/bin/bash
set -e

dnf install -y httpd mariadb105

echo "Hello from $(hostname)" > /var/www/html/index.html

systemctl enable --now httpd