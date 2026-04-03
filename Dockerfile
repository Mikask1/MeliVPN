FROM debian:bookworm-slim

# Install dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    iptables \
    iproute2 \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Install Tailscale
RUN curl -fsSL https://tailscale.com/install.sh | sh

# Create required directories
RUN mkdir -p /var/lib/tailscale /var/run/tailscale

# Copy app files
COPY entrypoint.sh /entrypoint.sh
COPY server.py /server.py
RUN chmod +x /entrypoint.sh

EXPOSE 8080

# Tailscale auth key (pass at runtime via --env or --env-file)
ENV TAILSCALE_API_KEY=""
ENV TAILSCALE_HOSTNAME="melivpn"

ENTRYPOINT ["/entrypoint.sh"]
