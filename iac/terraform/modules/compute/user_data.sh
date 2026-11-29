#!/bin/bash
# Demo page showing which instance and AZ answered. Uses only built-in Python;
# the app tier has no internet access to install packages.
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
AZ=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone)
ID=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id)

mkdir -p /var/www
cat > /var/www/index.html <<HTML
<!doctype html>
<html><head><meta charset="utf-8"><title>Bayou Clinic Partners</title></head>
<body style="font-family:Arial,sans-serif;background:#121212;color:#fff;padding:48px">
<h1 style="color:#FF9900">Bayou Clinic Partners &middot; EHR portal (demo)</h1>
<p>Served by <b>$ID</b> in <b>$AZ</b></p>
<p>Private subnet &middot; no public IP &middot; reached through CloudFront and AWS WAF</p>
</body></html>
HTML

cat > /etc/systemd/system/demo-web.service <<UNIT
[Unit]
Description=Demo web page
After=network-online.target

[Service]
WorkingDirectory=/var/www
ExecStart=/usr/bin/python3 -m http.server 80
Restart=always

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now demo-web
