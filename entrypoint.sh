#!/bin/sh
set -e

# Enable IP forwarding (required for exit node)
echo 1 > /proc/sys/net/ipv4/ip_forward
echo 1 > /proc/sys/net/ipv6/conf/all/forwarding 2>/dev/null || true

# Start tailscale daemon
tailscaled --state=/var/lib/tailscale/tailscaled.state --socket=/var/run/tailscale/tailscaled.sock &
TAILSCALED_PID=$!

# Wait for daemon to be ready
sleep 2

# Authenticate and advertise as exit node
tailscale up \
  --authkey="${TAILSCALE_API_KEY}" \
  --advertise-exit-node \
  --hostname="${TAILSCALE_HOSTNAME:-melivpn}" \
  --accept-routes \
  --accept-dns=false

echo "Tailscale exit node is up."
tailscale status

# Start keep-alive HTTP server (required for Render free tier)
python3 /server.py &

# Keep container alive
wait $TAILSCALED_PID
