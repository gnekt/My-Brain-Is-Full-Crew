# Running the Crew on local models

The Crew reads and writes every note of your vault through the model behind your agent platform. With a cloud model the content of your notes leaves your machine. To keep the vault on your machine, serve a model locally and point your platform to it. Claude Code, Codex CLI and OpenCode can each run on a local server and this guide covers three servers for them: [Ollama](https://ollama.com), [LM Studio](https://lmstudio.ai) and [llama.cpp](https://github.com/ggml-org/llama.cpp) (`llama-server`). Antigravity CLI cannot (see [Antigravity CLI](#antigravity-cli)).

> **What the project ran.** We ran the Crew on OpenCode with Ollama. Every other setup of this guide comes from the documentation of its vendor and was not run by the project. The page of the vendor is linked next to each setup and stays the reference when a command changes.

## Requirements

- One of the three platforms, installed and working in a terminal.
- One of the three servers with at least one model.
- A model with tool calling. Because the agents of the Crew read, create and move files through tool calls, a model without tool support can only answer in chat.
- A context window that holds the prompt of an agent. The prompts of the Crew agents are long. When the window is smaller than a prompt, the beginning of the prompt is cut and the agent loses its instructions. Ollama recommends at least 64k tokens for Claude Code and for Codex.

## Start a local server

| Server | Start it | Address | Context window |
|---|---|---|---|
| Ollama | `ollama serve` then `ollama pull qwen3:8b` | `http://127.0.0.1:11434` | `OLLAMA_CONTEXT_LENGTH=65536 ollama serve` |
| LM Studio | `lms server start --port 1234` | `http://127.0.0.1:1234` | See the [LM Studio documentation](https://lmstudio.ai/docs) |
| llama.cpp | `llama-server -hf <user>/<model> --port 9931` | `http://127.0.0.1:9931` | `-c 65536` (the default `0` takes the size from the model) |

`qwen3:8b` is an example and any model with tool support works the same way. `llama-server` downloads the model named by `-hf` from Hugging Face. Its README gives 9931 as the default of `--port` and the commands of this guide pass the port explicitly. Raise the context window only within what the memory of your machine allows.

## Claude Code

Sources: [Ollama for Claude Code](https://docs.ollama.com/integrations/claude-code), [LM Studio for Claude Code](https://lmstudio.ai/docs/integrations/claude-code), [README of `llama-server`](https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md), [environment variables of Claude Code](https://code.claude.com/docs/en/env-vars).

Install the Crew as usual:

```bash
bash scripts/launchme.sh --platform claude-code
```

Claude Code sends its requests to the address in `ANTHROPIC_BASE_URL`. Each of the three servers answers there with an API compatible with the Anthropic Messages API.

The subagents of the Crew ask for a model through an alias (`haiku`, `sonnet` or `opus`) that Claude Code resolves through one variable per alias (`ANTHROPIC_DEFAULT_HAIKU_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL` and `ANTHROPIC_DEFAULT_OPUS_MODEL`). Point the three variables to your local model because an alias left to its default resolves to a Claude model that a local server does not serve.

With Ollama:

```bash
export ANTHROPIC_BASE_URL=http://localhost:11434
export ANTHROPIC_AUTH_TOKEN=ollama
export ANTHROPIC_API_KEY=""
export ANTHROPIC_DEFAULT_HAIKU_MODEL=qwen3:8b
export ANTHROPIC_DEFAULT_SONNET_MODEL=qwen3:8b
export ANTHROPIC_DEFAULT_OPUS_MODEL=qwen3:8b
claude --model qwen3:8b
```

The other servers change the first three lines. The model name is the one your server lists.

| Server | `ANTHROPIC_BASE_URL` | `ANTHROPIC_AUTH_TOKEN` | Also |
|---|---|---|---|
| Ollama | `http://localhost:11434` | `ollama` (required and ignored by a local server) | `ANTHROPIC_API_KEY=""` |
| LM Studio | `http://localhost:1234` | `lmstudio` or your token when LM Studio requires authentication | `CLAUDE_CODE_ATTRIBUTION_HEADER=0` |
| llama.cpp | `http://127.0.0.1:9931` | The key given to `--api-key` when the server has one | |

The README of `llama-server` documents the Messages API and has no page for Claude Code. Its row follows the pattern of the other two servers.

`ollama launch claude --model qwen3:8b` writes the address and the token for you and starts Claude Code. Its page does not say how the aliases resolve. Export the three alias variables before you run it.

To keep the variables with the vault, put them under the `env` key of `.claude/settings.local.json`. This file applies to you in this project only and the Crew never writes it.

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "http://localhost:11434",
    "ANTHROPIC_AUTH_TOKEN": "ollama",
    "ANTHROPIC_API_KEY": "",
    "ANTHROPIC_MODEL": "qwen3:8b",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "qwen3:8b",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "qwen3:8b",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "qwen3:8b"
  }
}
```

## Codex CLI

Sources: [Ollama for Codex](https://docs.ollama.com/integrations/codex), [LM Studio for Codex](https://lmstudio.ai/docs/integrations/codex), [advanced configuration of Codex](https://developers.openai.com/codex/config-advanced), [subagents of Codex](https://developers.openai.com/codex/subagents).

Install the Crew as usual:

```bash
bash scripts/launchme.sh --platform codex-cli
```

The agents that the Crew builds for Codex name no model. Codex runs an agent without a model on the model of the session and here that model is your local one.

Codex ignores `model_provider` and `model_providers` in the `.codex/config.toml` of a project. The Crew installs that file in your vault. Choose the local provider on the command line or in your own `~/.codex/config.toml`.

Start Codex with `--oss` for Ollama or LM Studio:

```bash
codex --oss --local-provider ollama -m qwen3:8b
codex --oss --local-provider lmstudio -m openai/gpt-oss-20b
```

`--local-provider` chooses the server for one run. To make one the default, add `oss_provider = "ollama"` (or `"lmstudio"`) to `~/.codex/config.toml`. With neither of the two the interactive CLI asks you to choose and `codex exec` exits with an error.

Codex has no built-in provider for llama.cpp. Declare one in `~/.codex/config.toml`:

```toml
[model_providers.llamacpp]
name = "llama.cpp"
base_url = "http://127.0.0.1:9931/v1"
```

Then start Codex on it:

```bash
codex -c 'model_provider="llamacpp"' -m <model>
```

Codex talks to a provider through the Responses API, which `llama-server` exposes under `/v1/responses`. No vendor page documents the two together. The block above joins the custom provider of the Codex documentation with the address of `llama-server`.

## OpenCode

Sources: [providers of OpenCode](https://opencode.ai/docs/providers/).

Install the Crew for OpenCode:

```bash
bash scripts/launchme.sh --platform opencode
```

Each agent of the Crew declares a tier (`low`, `mid` or `high`) that the adapter maps to an Anthropic model such as `anthropic/claude-sonnet-4-5`. The adapter keeps that mapping only when OpenCode can reach Anthropic. This holds in two cases: (1) `~/.local/share/opencode/auth.json` lists the `anthropic` provider or (2) that file is missing and `ANTHROPIC_API_KEY` is in the environment. On a machine that has neither, the adapter writes the agent without a `model:` line and prints one line for each agent:

```text
  ! scribe.md: model anthropic/claude-sonnet-4-5 skipped (provider anthropic not configured — inherits session model)
```

An agent without a `model:` line runs on the model of the session, which you choose with the `model` key of `opencode.json` in the root of your vault. The installer already writes this file with the MCP servers of the Crew. Later updates replace only its `mcp` entries and keep your other keys. A model picked inside OpenCode with `/models` wins over the file for the current session.

### Ollama

OpenCode probes `http://127.0.0.1:11434`, discovers the completion models of the server and lists them in `/models` without any account or API key.

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "ollama/qwen3:8b"
}
```

The value is `ollama/` followed by the name of the model as Ollama lists it.

### LM Studio

OpenCode has built-in local discovery for LM Studio at `http://127.0.0.1:1234/v1`. The `model` key takes `lmstudio/` followed by the name of the model. Declare the provider only when LM Studio listens on another address:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "lmstudio": {
      "settings": { "baseURL": "http://gpu-host:1234/v1" }
    }
  }
}
```

### llama.cpp

OpenCode does not discover `llama-server`. Declare it as a custom OpenAI-compatible provider and list its model:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "llamacpp": {
      "name": "llama.cpp",
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "http://127.0.0.1:9931/v1" },
      "models": {
        "qwen3-8b": { "name": "Qwen3 8B" }
      }
    }
  },
  "model": "llamacpp/qwen3-8b"
}
```

The key under `models` is the name of the model as your server lists it. The two `providers` blocks follow the current providers page of OpenCode.

## Antigravity CLI

Antigravity CLI does not run the Crew on a local model. The platform offers a fixed list of models and its subagents accept only the tiers `inherit`, `flash` and `pro` ([custom subagents of Antigravity](https://antigravity.google/docs/subagents)). No setting of the CLI points it to a local server. To keep your vault on your machine, use Claude Code, Codex CLI or OpenCode.

## What stays on your machine

On the three platforms the model, the prompts and the content of your notes stay on your computer once the session runs on a local server. The MCP servers you enable are a different matter. A connector such as Gmail or Google Calendar sends its requests to that service whatever model you run. To keep the vault fully offline, leave the external connectors disabled in the MCP configuration of your platform:

| Platform | MCP configuration |
|---|---|
| Claude Code | `.mcp.json` |
| Codex CLI | `.codex/config.toml` |
| OpenCode | `opencode.json` |

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Claude Code: a subagent fails because its model is not found | An alias still resolves to a Claude model. Set `ANTHROPIC_DEFAULT_HAIKU_MODEL`, `ANTHROPIC_DEFAULT_SONNET_MODEL` and `ANTHROPIC_DEFAULT_OPUS_MODEL` to your local model. |
| Codex CLI: `codex exec --oss` exits with an error before it starts | No local provider is chosen. Pass `--local-provider` or add `oss_provider` to `~/.codex/config.toml`. |
| Codex CLI: a warning at startup names `model_provider` | The key is in the `.codex/config.toml` of the vault, which Codex ignores for providers. Move it to `~/.codex/config.toml`. |
| Codex CLI: an agent fails because `gpt-5.5` is not found | The agents were built before the Crew stopped naming a model. Rebuild with `bash scripts/updateme.sh`. |
| OpenCode fails with `Model unavailable` when it starts an agent | The agent still has `model: anthropic/...`. Unset `ANTHROPIC_API_KEY` and rebuild with `bash scripts/updateme.sh`. Deleting the `model:` line from the files in `.opencode/agents/` has the same effect. |
| OpenCode: `/models` shows no Ollama model | Check that `ollama serve` is running and that `ollama list` shows the model. Embedding models do not appear because OpenCode lists only models that report the `completion` capability. |
| The agent answers in chat without touching any file | The model has no tool support. Use a model whose page lists tools. |
| The agent ignores the rules of the Crew or of its role | The context window cut the prompt. Raise it (see [Start a local server](#start-a-local-server)) and restart the server. |
