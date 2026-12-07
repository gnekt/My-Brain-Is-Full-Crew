# Running the Crew on local models

The Crew reads and writes every note of your vault through the model behind your agent platform. With Claude Code or Codex CLI that model runs in the cloud and the content of your notes leaves your machine. To keep the vault on your machine, run the Crew in [OpenCode](https://opencode.ai) with a model served by [Ollama](https://ollama.com). OpenCode finds the models of a local Ollama server by itself. Its adapter in the Crew lets every agent run on the model you choose for the session.

## Requirements

- OpenCode installed and working in a terminal.
- Ollama installed, with at least one model pulled.
- A model with tool calling. Because the agents of the Crew read, create and move files through tool calls, a model without tool support can only answer in chat.

## 1. Start Ollama and pull a model

```bash
ollama serve
ollama pull qwen3:8b
```

`qwen3:8b` is the model of the OpenCode documentation and any other model with tool support works the same way. OpenCode probes `http://127.0.0.1:11434`, discovers the completion models of the server and lists them in `/models` without any account or API key.

The prompts of the Crew agents are long. When the context window of Ollama is smaller than a prompt, the beginning of the prompt is cut and the agent loses its instructions. Raise the window before starting the server, for example with `OLLAMA_CONTEXT_LENGTH=32768 ollama serve`, within what the memory of your machine allows.

## 2. Install the Crew for OpenCode

From the folder of the repository:

```bash
bash scripts/launchme.sh --platform opencode
```

Each agent of the Crew declares a tier (`low`, `mid` or `high`) that the adapter maps to an Anthropic model such as `anthropic/claude-sonnet-4-5`. The adapter keeps that mapping only when OpenCode can reach Anthropic. This holds in two cases: (1) `~/.local/share/opencode/auth.json` lists the `anthropic` provider or (2) that file is missing and `ANTHROPIC_API_KEY` is in the environment. On a machine that has neither, the adapter writes the agent without a `model:` line and prints one line for each agent:

```text
  ! scribe.md: model anthropic/claude-sonnet-4-5 skipped (provider anthropic not configured — inherits session model)
```

An agent without a `model:` line runs on the model of the session, which in this setup is your Ollama model.

## 3. Choose the model of the session

Add the `model` key to `opencode.json` in the root of your vault:

```json
{
  "$schema": "https://opencode.ai/config.json",
  "model": "ollama/qwen3:8b"
}
```

The value is `ollama/` followed by the name of the model as Ollama lists it. The installer already writes an `opencode.json` with the MCP servers of the Crew. Later updates replace only the `mcp` entries of that file and keep your `model` key. A model picked inside OpenCode with `/models` wins over the file for the current session.

## What stays on your machine

In this setup the model, the prompts and the content of your notes stay on your computer. The MCP servers you enable are a different matter. A connector such as Gmail or Google Calendar sends its requests to that service whatever model you run. To keep the vault fully offline, leave the external connectors disabled in `opencode.json`.

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| OpenCode fails with `Model unavailable` when it starts an agent | The agent still has `model: anthropic/...`. Unset `ANTHROPIC_API_KEY` and rebuild with `bash scripts/updateme.sh`. Deleting the `model:` line from the files in `.opencode/agents/` has the same effect. |
| `/models` shows no Ollama model | Check that `ollama serve` is running and that `ollama list` shows the model. Embedding models do not appear because OpenCode lists only models that report the `completion` capability. |
| The agent answers in chat without touching any file | The model has no tool support. Pull a model whose Ollama page lists tools. |
| The agent ignores the rules of the Crew or of its role | The context window cut the prompt. Raise `OLLAMA_CONTEXT_LENGTH` and restart `ollama serve`. |
