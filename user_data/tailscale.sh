#!/usr/bin/env bash

set -euxo pipefail

# Setup Tailscale
curl -fsSL https://tailscale.com/install.sh | sh

# Advertise route
tailscale set --advertise-routes=192.168.1.0/24

cat > /etc/sysctl.d/99-tailscale.conf << EOF
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF

sysctl -p /etc/sysctl.d/99-tailscale.conf

tailscale up --auth-key="$AUTH_KEY"

