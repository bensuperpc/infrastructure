# Apps

Each one has its own folder under `infrastructure/services/<category>/` (or `infrastructure/games/`), holding its compose file and its `<name>.env`.

## Core and admin (`services/infra`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `core` | `<DOMAIN>` | Public | Redirects to `www.<DOMAIN>`, and so does any unknown subdomain |
| `core` | `www.<DOMAIN>` | Public | Homepage, with the public services |
| `core` | `public.<DOMAIN>` | Public | Read-only view of the files in the `public_data` volume |
| `core` | `authelia.<DOMAIN>` | Public | Authelia login page |
| `core` | `homepage.<DOMAIN>` | Authelia | Private Homepage, with every service (`home.<DOMAIN>` redirects here) |
| `core` | - | - | Caddy and its backup, acme-dns for the wildcard certificate |
| `openssh` | - | SSH key | OpenSSH on port 2222: SFTP and rsync access to the data, see [Services](services.md#openssh) |
| `uptime-kuma` | `uptimekuma.<DOMAIN>` | Authelia | Uptime Kuma monitoring |
| `dozzle` | `dozzle.<DOMAIN>` | Authelia | Dozzle, for Docker logs |
| `argus` | `argus.<DOMAIN>` | Authelia | Argus, which watches for new app releases |

## AI (`services/ai`)

Setup and details are in the [local_ai README](../infrastructure/services/ai/README.md).

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `local_ai` | `openwebui.<DOMAIN>` | Authelia, users | Open WebUI: chat and RAG on top of Ollama |
| `local_ai` | `litellm.<DOMAIN>` | Authelia, users | LiteLLM, the proxy Open WebUI uses for external APIs and vLLM |
| `local_ai` | `opencode.<DOMAIN>` | Authelia | OpenCode coding agent |
| `local_ai` | `vscode.<DOMAIN>` | Authelia | VS Code server with the same tools as OpenCode |
| `local_ai` | `kiwix.<DOMAIN>` | Authelia, users | Offline documentation |
| `local_ai` | `docling.<DOMAIN>` | Authelia | Turns documents into Markdown |
| `local_ai` | `kroki.<DOMAIN>` | Authelia | Diagrams from text |
| `local_ai` | - | - | Ollama, Speaches for voice, SearXNG for the AI's web searches, Docker in Docker for OpenCode and VS Code server |
| `vllm` | - | - | vLLM, optional, runs together with `local_ai` |
| `strata` | `strata.<DOMAIN>` | Authelia | Strata, optional, runs together with `local_ai`: chat and monitor page |

## Dev (`services/dev`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `forgejo` | `git.<DOMAIN>` | Authelia | Forgejo and its runner (`forgejo.<DOMAIN>` redirects here) |
| `compiler-explorer` | `compiler-explorer.<DOMAIN>` | Authelia | Compiler Explorer |
| `dependency-track` | `dependency-track.<DOMAIN>` | Authelia | SBOM and vulnerability analysis |

## Tools (`services/tools`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `it-tools` | `it-tools.<DOMAIN>` | Public | IT tools |
| `omni-tools` | `omni-tools.<DOMAIN>` | Public | More IT tools |
| `cyberchef` | `cyberchef.<DOMAIN>` | Public | CyberChef: encoding, decoding, analysis |
| `bentopdf` | `bentopdf.<DOMAIN>` | Public | BentoPDF, PDF tools that run in the browser |
| `stirlingpdf` | `stirlingpdf.<DOMAIN>` | Authelia | Stirling PDF tools |
| `memos` | `memos.<DOMAIN>` | Authelia | Memos, for notes |
| `privatebin` | `privatebin.<DOMAIN>` | Authelia | Privatebin |

## Files (`services/files`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `dufs` | `dufs.<DOMAIN>` | Authelia | Dufs, to manage the files in `public_data` |
| `picoshare` | `picoshare.<DOMAIN>` | Authelia | Picoshare file sharing |
| `projectsend` | `projectsend.<DOMAIN>` | Authelia | ProjectSend file sharing |
| `psitransfer` | `transfer.<DOMAIN>` | Authelia | PsiTransfer file sharing (`psitransfer.<DOMAIN>` redirects here) |
| `syncthing` | `syncthing.<DOMAIN>` | Authelia, users | SyncThing file sync |

## Media (`services/media`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `jellyfin` | `jellyfin.<DOMAIN>` | Authelia, users | Jellyfin media server |
| `immich` | `immich.<DOMAIN>` | Authelia, users | Immich, photos and videos |
| `qbittorrent` | `torrent.<DOMAIN>` | Authelia, users | qBittorrent (`qbittorrent.<DOMAIN>` redirects here) |
| `transmission` | `transmission.<DOMAIN>` | Authelia | Transmission torrent client |

## Web (`services/web`)

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `wordpress` | `wordpress.<DOMAIN>` | Public | WordPress site |
| `searxng` | `searxng.<DOMAIN>` | Authelia, users | SearXNG, the self-hosted search engine |

## Games (`games`)

Each game server comes with its own backup. They don't need `core`.

| Profile | Address | Access | Description |
| ------- | ------- | ------ | ----------- |
| `7daystodie` | - | - | 7 Days to Die |
| `minecraft` | - | - | Minecraft, with BlueMap and Plan on their own ports |
| `satisfactory` | - | - | Satisfactory |
| `teamfortress2` | - | - | Team Fortress 2. Its backup has a separate profile, `teamfortress2_backup` |
