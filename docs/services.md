# Services

Most services work as soon as they start, these are the ones that need a bit of setup the first time, secrets and settings all live in `infrastructure/.env`, see [Configuration](configuration.md).

## Authelia - user database

If `infrastructure/services/infra/authelia/config/users_database.yml` doesn't exist yet, `make init` creates it with a single admin, built from `AUTHELIA_ADMIN_USER`, `AUTHELIA_ADMIN_EMAIL` and `AUTHELIA_ADMIN_PASSWORD` in `infrastructure/.env`.

To change the password or add users, edit that file yourself. Passwords are stored as argon2 hashes, and you can generate one with:

```sh
docker run --rm authelia/authelia:4.39.28 authelia crypto hash generate argon2 --password 'MyPassword'
```


## Dozzle - user account

Dozzle reads its users from [users.yml](../infrastructure/services/infra/dozzle/config/users.yml). This generates an entry you can paste in:

```sh
docker run -it --rm amir20/dozzle generate bensuperpc --password mypassword --email bensuperpc@gmail.com --name "bensuperpc"
```

## OpenSSH

First, replace [id_ed25519.pub](../infrastructure/services/infra/openssh/config/authorized_keys/id_ed25519.pub) with your own public SSH key.

OpenSSH (profile `openssh`) listens on port **2222**. You log in as `admin` with that key, and you get SFTP and rsync access to `public_data`, `private_data`, Caddy's certificates (read only), the backups, and the game servers' data and backups:

```sh
ssh -p 2222 admin@<DOMAIN>
```

## local_ai

Once everything is downloaded (about 20 GB), the `local_ai` app runs fully offline. Ollama needs a GPU with Vulkan (AMD or Intel, through `/dev/dri`). vLLM and Strata are optional and need an AMD GPU with ROCm (`/dev/kfd` and `/dev/dri`).

| Service | Role | First access |
| --- | --- | --- |
| Open WebUI | Chat, RAG, voice | Whoever creates the first account becomes admin |
| OpenCode | Coding agent with offline docs (Kiwix) | `docker exec opencode opencode pair --url https://opencode.<DOMAIN>` |
| VS Code server | Editor | Password: `VSCODE_SERVER_PASSWORD` |
| LiteLLM | Proxy for external APIs (OpenAI, Anthropic...) | `litellm.<DOMAIN>`, `admin` / `LITELLM_UI_PASSWORD` |
| Ollama | Local models (`OLLAMA_MODEL`, `EMBEDDING_MODEL`) | Pull the models first, see below |
| Speaches | Speech to text and text to speech (CPU) | - |
| vLLM | Hugging Face models (`VLLM_MODEL`), optional, profile `vllm` | Has to be added in LiteLLM, see below |
| Strata | Faster engine for MoE models (`STRATA_MODEL`), optional, profile `strata` | `strata.<DOMAIN>` (chat and monitor, asks for `STRATA_API_KEY`) |

Open WebUI and OpenCode can't reach the internet directly. Their web searches go through SearXNG, and only to the domains in [whitelist.txt](../infrastructure/services/ai/searxng/config/whitelist.txt).

Ollama doesn't download any model by itself. You pull them yourself, either from the Ollama library or as GGUF files from Hugging Face:

```bash
docker exec ollama ollama pull qwen3.8:27b
docker exec ollama ollama pull qwen4:35b-a3b-q4_K_M
docker exec ollama ollama pull nomic-embed-text-v2-moe # Mandatory embedding model
docker exec ollama ollama pull gemma4:12b
docker exec ollama ollama pull qwen3.5:9b
docker exec ollama ollama pull hf.co/byteshape/Qwen3.8-27B-GGUF:IQ4_XS-3.84bpw
docker exec ollama ollama pull hf.co/bartowski/Qwen4-35B-A3B-GGUF:Q6_K_L
```

vLLM (profile `vllm`) isn't declared in LiteLLM, so you add it by hand. Once the `vllm` container is healthy, go to `litellm.<DOMAIN>`, then *Models* > *Add Model*. Pick the *OpenAI-Compatible Endpoints* provider, and use `VLLM_MODEL` as the model, `http://vllm:8000/v1` as the API base and `VLLM_API_KEY` as the API key.

## Team Fortress 2 - Steam GSLT

`make init` will remind you about this one, put your token from [steamcommunity.com/dev/managegameservers](https://steamcommunity.com/dev/managegameservers) in `TEAMFORTRESS2_SRCDS_TOKEN`, in `infrastructure/.env`.

## Dependency-Track - first login

It starts with `admin` / `admin` as credentials. **Change them the first time you log in.**

## Argus - GitHub token

Argus checks about 30 GitHub projects every hour. That fits within the 60 requests per hour GitHub allows without a token. If you need more, set `ARGUS_GITHUB_TOKEN` in `infrastructure/.env` to a fine-grained token that has no permissions at all.

## Forgejo

### Installation

The first time you open `git.<DOMAIN>`, you get Forgejo's installation wizard, already filled in from [forgejo.env](../infrastructure/services/dev/forgejo/forgejo.env). Create the administrator account there.

When it's done, the wizard writes `INSTALL_LOCK = true` to Forgejo's `app.ini`. Don't set `FORGEJO__security__INSTALL_LOCK` in `forgejo.env`. Forgejo applies the `FORGEJO__*` variables on every start, and a `false` there would break the installation.

### Runner

The `forgejo` app comes with a runner that registers itself, so there's nothing to do by hand. `forgejo_runner_register` waits for the installation wizard to finish, registers the runner in Forgejo with `FORGEJO_RUNNER_SECRET` (generated by `make init`), and exits. Then `forgejo_runner` starts with [runner.yml](../infrastructure/services/dev/forgejo/config/runner.yml).

The labels you can use in `runs-on:` are `docker` (Node 22), plus `ubuntu-latest`, `ubuntu-24.04` and `ubuntu-22.04`, which use the `ghcr.io/catthehacker/ubuntu` images. To change them, edit `runner.yml` and run `docker restart forgejo_runner`.

`actions/checkout` and the other actions are downloaded from `https://data.forgejo.org`. Jobs talk to Forgejo directly at `http://forgejo:3000`, without going through Authelia.

## qBittorrent

If you want the VueTorrent theme, open the qBittorrent settings and go to the `webui` section. Check `Use alternative webui` and type `/vuetorrent` in the text field.
