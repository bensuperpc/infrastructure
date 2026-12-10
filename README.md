# Infrastructure

_This is my self-hosted setup, it's a big pile of open source services running in Docker Compose behind a single Caddy reverse proxy, and Authelia login._

## What's in it

| What for | What runs |
| -------- | --------- |
| Front door | Caddy 2 for HTTP and HTTPS, with one Let's Encrypt wildcard certificate obtained through acme-dns |
| Login | Authelia, SSO in front of everything private |
| Dashboards | Homepage, one public and one private. Services get onto them through their Docker labels |
| AI (`local_ai`) | Ollama (on Vulkan), Open WebUI, LiteLLM, OpenCode, VS Code server, Kiwix, Docling, Kroki, Speaches for voice, and vLLM or Strata |
| Search | SearXNG, as a regular search engine and as the web search of `local_ai` |
| Media | Jellyfin (my Netflix/Disney+), Immich for photos and videos (instead of Google Photos), qBittorrent and Transmission for torrents |
| Dev | Forgejo (the Gitea fork) with its Actions runner, Compiler Explorer, Dependency-Track for SBOMs and vulnerability tracking |
| Files | SyncThing to keep folders in sync, Dufs as a file server, PsiTransfer, ProjectSend and Picoshare to share files, OpenSSH for SFTP and rsync access to the data |
| Small tools | it-tools, omni-tools and CyberChef for IT stuff, Stirling PDF and BentoPDF for PDFs, Privatebin, Memos for notes |
| Website | WordPress, served by Caddy over FastCGI |
| Monitoring | Uptime Kuma to check what's up, Dozzle for the Docker logs, Argus to tell me when an app has a new release |
| Updates | Renovate, on GitHub: pull requests when new image versions come out |
| Backups | Restic, for Caddy, WordPress and the game servers |
| Games | Satisfactory, Minecraft, 7 Days to Die, Team Fortress 2 |

[Apps](docs/apps.md) has the full list, app by app, with their profiles and subdomains.

## Architecture

This is roughly how traffic flows. It doesn't show every service:

```mermaid
flowchart LR
    internet((Internet))

    subgraph core["core"]
        caddy["Caddy<br/>HTTPS, wildcard certificate"]
        acme["acme-dns"]
        authelia["Authelia<br/>login"]
        homepage["Homepage<br/>public and private"]
    end

    pubsites["Public websites<br/>IT tools, PDF tools, Wordpress, public files"]
    privsites["Protected websites<br/>Forgejo, Jellyfin, Immich, file sharing, monitoring..."]

    subgraph ai["local_ai"]
        openwebui["Open WebUI"]
        opencode["OpenCode, VS Code server"]
        litellm["LiteLLM"]
        ollama["Ollama (GPU)"]
        vllm["vLLM, Strata (optional)"]
        aitools["SearXNG, Kiwix, Docling, Speaches"]
    end

    games["Game servers<br/>Minecraft, Satisfactory, 7 Days to Die, TF2"]
    ssh["OpenSSH"]

    internet -- "80, 443" --> caddy
    internet -- "53" --> acme
    caddy -- "certificate" --> acme
    caddy -- "login" --> authelia
    caddy --> homepage
    caddy --> pubsites
    caddy -- "after login" --> privsites
    caddy -- "after login" --> openwebui & opencode
    openwebui --> ollama & litellm & aitools
    opencode --> ollama & aitools & vllm
    litellm --> vllm
    internet -- "game ports" --> games
    internet -- "2222" --> ssh
```

## Quick start

```sh
git clone --recurse-submodules --remote-submodules https://github.com/bensuperpc/infrastructure.git
cd infrastructure
make init   # creates infrastructure/.env: secrets, domain, COMPOSE_PROFILES
make up
```

`make init` sets things up for a local test on `bensuperpc.localhost`. When you want to put it online, [Configuration](docs/configuration.md) tells you what to change.

## Documentation

| Page | What you'll find there |
| ---- | ---------------------- |
| [Installation](docs/installation.md) | Requirements, ports, starting and stopping, apps and profiles, Docker networks |
| [Configuration](docs/configuration.md) | `infrastructure/.env`, the domain, local testing, the wildcard certificate |
| [Apps](docs/apps.md) | Every app: its profile, its subdomain, and who can access it |
| [Services](docs/services.md) | First-time setup for the services that need it: Authelia, Forgejo, OpenSSH... |
| [local_ai](infrastructure/services/ai/README.md) | The AI services: what runs, first-time setup, Ollama models, vLLM, checks |
| [Maintenance](docs/maintenance.md) | Updates with Renovate, adding or removing an app, Docker volumes and their export |
| [Sources](docs/sources.md) | Projects and tutorials I used |

## License

MIT, see [LICENSE](LICENSE).
