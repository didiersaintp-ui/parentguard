# WireGuard VPN Gateway with management interface
FROM alpine:3.19

# Install WireGuard and dependencies
RUN apk add --no-cache \
    wireguard-tools \
    iptables \
    ip6tables \
    curl \
    bash \
    envsubst

# Install wg-easy for management
WORKDIR /app

# Copy management scripts
COPY scripts/ /app/scripts/
COPY config/ /app/config/

RUN chmod +x /app/scripts/*.sh

# Create wireguard directory
RUN mkdir -p /etc/wireguard

# Expose ports
EXPOSE 51820/udp  # WireGuard
EXPOSE 51821/tcp  # Management UI

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
    CMD wg show || exit 1

ENTRYPOINT ["/app/scripts/entrypoint.sh"]

LABEL org.opencontainers.image.vendor="ParentGuard" \
      org.opencontainers.image.title="ParentGuard VPN Gateway" \
      org.opencontainers.image.description="WireGuard VPN gateway with content filtering"
