FROM caddy:2.11.9-builder-alpine AS builder

# renovate: datasource=go depName=github.com/caddy-dns/acmedns
ARG CADDY_ACMEDNS_VERSION=v0.7.0

# renovate: datasource=go depName=github.com/mholt/caddy-l4
ARG CADDY_L4_VERSION=v0.1.3

RUN xcaddy build --with github.com/caddy-dns/acmedns@${CADDY_ACMEDNS_VERSION} \
    --with github.com/mholt/caddy-l4@${CADDY_L4_VERSION}

FROM caddy:2.11.9-alpine

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
