# Installation

## Requirements

You'll need [Docker](https://docs.docker.com/install/) with [Docker Compose](https://docs.docker.com/compose/install/), plus [Git](https://git-scm.com/book/en/v2/Getting-Started-Installing-Git), GNU Make and Python 3. You also need a [domain name](https://www.ovh.com/world/domains/) (mine is at OVH). On your router, open the ports for the apps you actually run. They're all listed below.

## Ports

| Port number | Profile | Service       | Description       |
| ----------- | ------- | ------------- | ----------------- |
| 53 (TCP and UDP) | `core` | acme-dns | DNS for the wildcard certificate |
| 80, 443 (TCP and UDP) | `core` | Caddy | HTTP and HTTPS traffic |
| 22          | `forgejo` | Forgejo   | Git over SSH |
| 2222        | `openssh` | OpenSSH   | General SSH access (SFTP, rsync) |
| 6881 (TCP and UDP) | `qbittorrent` | qBittorrent | Torrent peers |
| 7777 (TCP and UDP), 8888 | `satisfactory` | Satisfactory | Game server |
| 25565       | `minecraft` | Minecraft | Game server |
| 8100        | `minecraft` | BlueMap   | Web map of the Minecraft world |
| 8804        | `minecraft` | Plan      | Minecraft player stats |
| 26900 to 26902 | `7daystodie` | 7 Days to Die | Game server |
| 27015 (TCP and UDP) | `teamfortress2` | Team Fortress 2 | Game server |

Ollama listens on 127.0.0.1:11434 as well, but that one is only for the host.

All published ports bind to `LISTEN_ADDRESS`, see [Configuration](configuration.md).

## Start and stop

Clone the repo and run `make init`, as in the [Quick start](../README.md#quick-start). That creates `infrastructure/.env`, which [Configuration](configuration.md) goes through.

After that, `make up` starts the containers in the background, `make stop` stops them and `make down` removes them:

```sh
make up
make stop
make down
```

The first `make up` builds the local images (caddy, opencode, vscode-server, compiler-explorer, local-ai-init). They get rebuilt whenever their [Dockerfiles](../infrastructure/images/) change. I never pull them from a registry, because a registry could serve a different image under the same name.

## Apps and profiles

Everything is one Docker Compose project, [infrastructure/compose.yml](../infrastructure/compose.yml). It includes one `docker-compose.yml` per category (`services/ai/`, `services/media/`, `games/`...), and each of those includes the compose files of its apps. Every app has a profile with the same name as the app. `COMPOSE_PROFILES` in `infrastructure/.env` picks which ones run:

```sh
COMPOSE_PROFILES=core,local_ai,openssh
```

[Apps](apps.md) lists every profile. A few profiles cover more than one app:

- `core` is Caddy, acme-dns, Authelia and Homepage. The websites need these, the game servers don't.
- `local_ai` is Ollama, Open WebUI, LiteLLM, OpenCode, VS Code server, Kiwix, Docling, Kroki, SearXNG (for the AI) and Speaches. They depend on each other, so they share one profile, see the [local_ai README](../infrastructure/services/ai/README.md).
- `vllm`, `strata` and `teamfortress2_backup` are optional extras for `local_ai` and Team Fortress 2.

Under the hood, `make` just runs `docker compose` in the repo's `infrastructure/` folder. You can do the same yourself:

```sh
cd infrastructure
docker compose up -d                       # the apps of COMPOSE_PROFILES
docker compose --profile jellyfin up -d    # one more app, the others are not touched
docker compose --profile jellyfin down     # stops only this app
docker compose --profile '*' down          # stops every app, like make down
docker compose --profile local_ai up -d kroki   # one service of an app, for a test
```

## Docker networks

With everything enabled, the project can create more than 30 networks. You can raise the number of networks Docker is able to hand out by setting its default address pools in `/etc/docker/daemon.json`, then restarting Docker:

```json
{
  "default-address-pools": [
    { "base": "172.30.0.0/16", "size": 24 },
    { "base": "172.31.0.0/16", "size": 24 }
  ]
}
```
