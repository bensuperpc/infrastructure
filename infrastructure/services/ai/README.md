# local_ai

My local AI setup: chat, coding agent, voice, document tools and offline documentation, all in one Docker Compose profile. Once everything is downloaded (about 20 GB), it runs fully offline.

The rest of the infrastructure is described in the [main README](../../../README.md).

## What's in it

| Service | Role | Address | Access |
| ------- | ---- | ------- | ------ |
| Open WebUI | Chat, RAG and voice, on top of Ollama | `openwebui.<DOMAIN>` | Authelia, users |
| OpenCode | Coding agent with offline docs (Kiwix) | `opencode.<DOMAIN>` | Authelia |
| VS Code server | Editor with the same tools as OpenCode | `vscode.<DOMAIN>` | Authelia |
| LiteLLM | Proxy Open WebUI uses for external APIs (OpenAI, Anthropic...) and vLLM | `litellm.<DOMAIN>` | Authelia, users |
| Ollama | Local models (`OLLAMA_MODEL`, `EMBEDDING_MODEL`) | - | - |
| Kiwix | Offline documentation | `kiwix.<DOMAIN>` | Authelia, users |
| Docling | Turns documents into Markdown | `docling.<DOMAIN>` | Authelia |
| Kroki | Diagrams from text | `kroki.<DOMAIN>` | Authelia |
| Speaches | Speech to text and text to speech (CPU) | - | - |
| SearXNG | Web search for the AI only, not the one on `searxng.<DOMAIN>` | - | - |
| Docker in Docker | Docker for OpenCode and VS Code server | - | - |
| vLLM | Hugging Face models (`VLLM_MODEL`), optional, profile `vllm` | - | - |
| Strata | Faster engine for MoE models (`STRATA_MODEL`), optional, profile `strata` | `strata.<DOMAIN>` | Authelia |

Everything except `vllm` and `strata` shares the `local_ai` profile, because the services depend on each other. `vllm` and `strata` are extras that run together with it.

## Architecture

```mermaid
flowchart LR
    caddy["Caddy<br/>after Authelia login"]

    subgraph ai["local_ai"]
        openwebui["Open WebUI"]
        opencode["OpenCode, VS Code server"]
        litellm["LiteLLM"]
        ollama["Ollama (GPU)"]
        vllm["vLLM, Strata (optional)"]
        aitools["SearXNG, Kiwix, Docling, Speaches"]
    end

    caddy --> openwebui & opencode
    openwebui --> ollama & litellm & aitools
    opencode --> ollama & aitools & vllm
    litellm --> vllm
```

The services talk to each other on the internal `local-ai` Docker network, which has no internet access. Open WebUI and OpenCode can't reach the internet directly: their web searches go through SearXNG, and only to the domains in [whitelist.txt](searxng/config/whitelist.txt).

## Requirements

- Ollama needs a GPU with Vulkan (AMD or Intel, through `/dev/dri`).
- vLLM and Strata are optional and need an AMD GPU with ROCm (`/dev/kfd` and `/dev/dri`).
- Ollama also listens on `127.0.0.1:11434`, but that one is only for the host.

## Start

Add `local_ai` to `COMPOSE_PROFILES` in `infrastructure/.env`, plus `vllm` or `strata` if you want them (see [Apps and profiles](../../../docs/installation.md#apps-and-profiles)), then:

```sh
COMPOSE_PROFILES=core,local_ai
make up
```

The first start downloads the offline documentation: `kiwix-zim` fetches the ZIM files for Kiwix and `local-ai-init` fetches Markdown docs for OpenCode and VS Code server. Both exit when they are done, and skip what is already there.

To start only one service, for a test:

```sh
cd infrastructure
docker compose --profile local_ai up -d kroki
```

## Settings

All of them are in `infrastructure/.env`, see [Configuration](../../../docs/configuration.md).

| Variable | What it sets |
| -------- | ------------ |
| `OLLAMA_MODEL` | Chat model, used by OpenCode and Open WebUI |
| `EMBEDDING_MODEL` | Embedding model, used by the RAG of Open WebUI |
| `SPEACHES_STT_MODEL`, `SPEACHES_TTS_MODEL`, `SPEACHES_TTS_VOICE` | Speech to text and text to speech models |
| `VLLM_MODEL` | Model served by vLLM |
| `STRATA_FAMILY`, `STRATA_MODEL` | Model family and quantization (or pack) served by Strata |
| `LOCAL_AI_WORKSPACE`, `LOCAL_AI_DOCS` | Volumes for the workspace of OpenCode and VS Code server, and their offline docs |

## First access

| Service | What to do |
| ------- | ---------- |
| Open WebUI | Whoever creates the first account becomes admin |
| OpenCode | `docker exec opencode opencode pair --url https://opencode.<DOMAIN>` |
| VS Code server | Password: `VSCODE_SERVER_PASSWORD` |
| LiteLLM | `litellm.<DOMAIN>`, `admin` / `LITELLM_UI_PASSWORD` |
| Ollama | Pull the models first, see below |
| vLLM | Has to be added in LiteLLM, see below |
| Strata | `strata.<DOMAIN>`, it asks for `STRATA_API_KEY` |

### Ollama models

Ollama doesn't download any model by itself. You pull them yourself, either from the Ollama library or as GGUF files from Hugging Face:

```bash
docker exec ollama ollama pull qwen3.8:27b
docker exec ollama ollama pull qwen4:35b-a3b-q4_K_M
docker exec ollama ollama pull nomic-embed-text-v2-moe # Mandatory embedding model
docker exec ollama ollama pull gemma4:12b
docker exec ollama ollama pull qwen3.5:9b
docker exec ollama ollama pull openbmb/minicpm5-2b
docker exec ollama ollama pull hf.co/byteshape/Qwen3.8-27B-GGUF:IQ4_XS-3.84bpw
docker exec ollama ollama pull hf.co/bartowski/Qwen4-35B-A3B-GGUF:Q6_K_L
```

### vLLM in LiteLLM

vLLM (profile `vllm`) isn't declared in LiteLLM, so you add it by hand. Once the `vllm` container is healthy, go to `litellm.<DOMAIN>`, then *Models* > *Add Model*. Pick the *OpenAI-Compatible Endpoints* provider, and use `VLLM_MODEL` as the model, `http://vllm:8000/v1` as the API base and `VLLM_API_KEY` as the API key.

## Checking that it works

With the stack running, this checks the containers, every service as OpenCode sees it, a few real calls (a short Ollama answer, an embedding, a web search, diagrams, the ZIM files) and that the websites are behind Authelia:

```sh
make check-local-ai
```
