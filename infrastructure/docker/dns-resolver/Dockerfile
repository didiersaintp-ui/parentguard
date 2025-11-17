# Custom CoreDNS with blocklist plugin
FROM golang:1.21-alpine AS builder

WORKDIR /build

# Install build dependencies
RUN apk add --no-cache git make

# Clone CoreDNS
RUN git clone --depth 1 --branch v1.11.1 https://github.com/coredns/coredns.git .

# Add custom blocklist plugin to plugin.cfg
RUN echo "blocklist:github.com/parentguard/coredns-blocklist" >> plugin.cfg

# Build CoreDNS with custom plugins
RUN go generate && \
    go build -o coredns .

# Production stage
FROM alpine:3.19

# Install ca-certificates for HTTPS
RUN apk add --no-cache ca-certificates

# Create coredns user
RUN addgroup -g 1001 -S coredns && \
    adduser -S coredns -u 1001 -G coredns

WORKDIR /app

# Copy CoreDNS binary
COPY --from=builder /build/coredns /app/coredns

# Copy configuration
COPY Corefile /app/Corefile
COPY blocklists /app/blocklists

# Change ownership
RUN chown -R coredns:coredns /app

USER coredns

EXPOSE 53 53/udp
EXPOSE 9153

ENTRYPOINT ["/app/coredns"]
CMD ["-conf", "/app/Corefile"]

LABEL org.opencontainers.image.vendor="ParentGuard" \
      org.opencontainers.image.title="ParentGuard DNS Resolver" \
      org.opencontainers.image.description="DNS filtering service with custom blocklists"
