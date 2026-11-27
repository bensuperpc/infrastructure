# Configuration

## infrastructure/.env

All secrets and settings live in one file, `infrastructure/.env`. It's gitignored. `make init` generates it from [.env.example](../infrastructure/.env.example) and swaps every `__GENERATE__` for a random value. `COMPOSE_PROFILES` is in there too, and it decides which apps run ([Apps and profiles](installation.md#apps-and-profiles) has the details).

Each service also has a `<name>.env` file next to its compose file. Those are tracked in git and contain no secrets. They reference values from the main file as `${NAME}` instead, like `DATABASE_URL=postgresql://litellm:${LITELLM_DB_PASSWORD}@litellm-postgres:5432/litellm`. A database and its client always end up with the same password that way.

Watch out for variables exported in your shell (`DOMAIN`, `COMPOSE_PROFILES`...). They take precedence over `infrastructure/.env`, so unset them before running `make`.

## Domain

You set the domain and how certificates are handled once, in `infrastructure/.env`:

| Variable | Online | Local testing (what `make init` sets by default) |
| -------- | ------ | ------------------------------------------------ |
| `DOMAIN` | `example.com` | `bensuperpc.localhost` |
| `TLS` | `acme-dns`: Let's Encrypt wildcard certificate, see below | `internal`: Caddy's own CA |
| `LISTEN_ADDRESS` | `0.0.0.0` | `127.0.0.1` |

`LISTEN_ADDRESS` covers every published port: Caddy, acme-dns, SSH (Forgejo and OpenSSH), qBittorrent and the game servers.

[Apps](apps.md) lists the subdomain each app uses.

## Local testing

Names under `*.localhost` resolve to 127.0.0.1 on their own, so you don't have to edit `/etc/hosts`. Caddy signs the certificates with its own CA, which means Authelia works exactly like it does online. You just have to import Caddy's root certificate in your browser after the first start. This command writes it to `caddy-root.crt`:

```sh
make caddy-root
```

acme-dns also starts locally, on 127.0.0.1:53, but nothing uses it.

## Wildcard certificate (acme-dns)

Online (`TLS=acme-dns`), Caddy asks Let's Encrypt for a single certificate covering `*.<DOMAIN>`, plus one for `<DOMAIN>` itself, rather than one per subdomain. It renews it automatically. To validate it, Let's Encrypt looks up the TXT record `_acme-challenge.<DOMAIN>`, and [acme-dns](https://github.com/acme-dns/acme-dns) answers that on port 53.

Setting it up:

1. At the DNS provider for `<DOMAIN>` (OVH in my case), add these records once:

   ```
   ns-acme   IN A    <public IP>
   acme      IN NS   ns-acme.<DOMAIN>.
   ```

2. Open port 53 to the server, UDP and TCP.
3. Set `TLS=acme-dns` in `infrastructure/.env`, then register Caddy's account on acme-dns. The account gets saved in `infrastructure/.env`:

   ```bash
   make acme-dns-register
   ```

4. The command prints a record. Add it at your DNS provider (again, only once):

   ```
   _acme-challenge   IN CNAME   <ACME_DNS_SUBDOMAIN>.acme.<DOMAIN>.
   ```

5. Run `make up`, after a few seconds, `docker logs caddy 2>&1 | grep 'certificate obtained'` should show `*.<DOMAIN>`.
