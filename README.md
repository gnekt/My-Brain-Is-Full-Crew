<h1 align="center">🧠 My Brain Is Full Crew</h1>

<p align="center">
  <strong>A second brain for people who are too exhausted to maintain a second brain.</strong>
</p>

<p align="center">
  You dump messy thoughts in chat while 8 AI agents and 14 skills file your notes, connect ideas, transcribe meetings and track email and deadlines on <strong>Claude Code</strong>, <strong>Codex CLI</strong>, <strong>Antigravity CLI</strong> and <strong>OpenCode</strong> in any language.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Claude_Code-555555?style=for-the-badge" alt="Claude Code" />
  <img src="https://img.shields.io/badge/Antigravity_CLI-555555?style=for-the-badge" alt="Antigravity CLI" />
  <img src="https://img.shields.io/badge/OpenCode-555555?style=for-the-badge" alt="OpenCode" />
  <img src="https://img.shields.io/badge/Codex_CLI-555555?style=for-the-badge" alt="Codex CLI" />
</p>

<p align="center">
  <a href="https://discord.gg/EUnQmABw8s">
    <img src="https://img.shields.io/badge/Join_the_Community-Discord-5865F2?style=for-the-badge&logo=discord&logoColor=white" alt="Join Discord" />
  </a>
</p>

<p align="center">
  <a href="#quick-start">Quick Start</a> · <a href="#the-crew">The Crew</a> · <a href="#skills">Skills</a> · <a href="#platforms-and-architecture">Platforms</a> · <a href="#integrations-and-updating">Integrations</a> · <a href="#contributing">Contribute</a>
</p>

---

## Why I built this

I am a PhD researcher and my working memory eventually stopped keeping up with papers, meetings, emails and half-formed ideas. Every Obsidian setup I tried felt like a second job because it expected me to browse folders, maintain tags and keep a structure clean by hand. I needed a brain dump system where chat is the only interface and the agents handle filing, linking, searching and inbox triage in the language I naturally write in.

Works with **Obsidian** or with any **plain Markdown folder** (Obsidian is optional because every agent reads and writes standard `.md` files with YAML frontmatter).

---

## Quick start

Prerequisites: one supported agent platform (**Claude Code**, **Codex CLI**, **Antigravity CLI** or **OpenCode**) and a folder for your notes (an Obsidian vault or a plain Markdown directory).

```bash
cd /path/to/your-vault
git clone https://github.com/gnekt/My-Brain-Is-Full-Crew.git
cd My-Brain-Is-Full-Crew
bash scripts/launchme.sh
```

The installer asks which platform you use (or pass `--platform claude-code|codex-cli|antigravity-cli|opencode`), builds the native files from a single source and installs them into your vault folder.

Then open your agent platform inside your vault folder and say:

> **"Initialize my vault"**

The `/onboarding` skill asks about your role, language, areas and integrations, then writes `Meta/vault-map.md`. If you already have an existing vault with your own folder names, onboarding maps your existing folders without renaming anything (see [docs/vault-mapping.md](docs/vault-mapping.md)).

See [docs/getting-started.md](docs/getting-started.md) for a beginner walkthrough and [docs/examples.md](docs/examples.md) for real prompts and outputs.

---

## The Crew

A root dispatcher routes each message to a **skill** (for multi-step conversations) or an **agent** (for focused single-shot tasks) and chains follow-up agents when needed. All agents respond in the language you write in.

| Agent | Role | What it handles |
|---|---|---|
| **Architect** | Vault structure | Runs onboarding, creates folders and MOCs, builds custom agents |
| **Scribe** | Note capture | Turns messy dumps into clean Markdown notes with metadata summaries |
| **Sorter** | Inbox triage | Files inbox notes, tags confidence and logs moves for rollback |
| **Seeker** | Search and retrieval | Searches frontmatter metadata first, then falls back to full text |
| **Connector** | Knowledge graph | Finds missing wikilinks and updates MOCs (gates low-confidence notes) |
| **Librarian** | Vault maintenance | Audits links, duplicates, frontmatter and recent filing accuracy |
| **Transcriber** | Audio and meetings | Turns recordings and transcripts into structured meeting notes |
| **Postman** | Email and calendar | Bridges Gmail (`gws`), Hey.com (`hey`) and Google Calendar |

You can also create your own domain-specific agents without writing code by saying **"create a new agent"** (`/create-agent`). Custom agents coordinate through the same dispatcher and are never overwritten by updates.

---

## Skills

| Skill | Purpose |
|---|---|
| `/onboarding` | Guided first-time setup and existing-vault mapping |
| `/create-agent`, `/manage-agent` | Create, edit, list or remove custom agents |
| `/inbox-triage` | Classify and file notes from your inbox |
| `/email-triage`, `/meeting-prep`, `/weekly-agenda`, `/deadline-radar` | Email triage, meeting briefs, weekly plans and deadline tracking |
| `/transcribe` | Turn audio recordings or transcripts into structured notes |
| `/vault-audit`, `/deep-clean`, `/defrag`, `/tag-garden` | Health checks, classification audits, defragmentation and tag cleanup |
| `/contact-sync` | Sync contacts to Apple Contacts on macOS via MCP |

---

## Platforms and architecture

One source tree (`agents/`, `skills/`, `hooks/`, `mcp/`, `references/`, `DISPATCHER.md`) compiles through platform adapters in `adapters/` into native files for each client:

| Platform | Models | Install command | Installed layout | Dispatcher |
|---|---|---|---|---|
| **Claude Code** (CLI & Desktop) | Claude Haiku, Sonnet and Opus | `bash scripts/launchme.sh --platform claude-code` | `.claude/` | `CLAUDE.md` |
| **Antigravity CLI** (`agy`) | Gemini Flash and Pro | `bash scripts/launchme.sh --platform antigravity-cli` | `.agents/plugins/mbif-crew/` | `rules/AGENTS.md` |
| **OpenCode** | Claude Haiku, Sonnet and Opus or the model of the session from any provider | `bash scripts/launchme.sh --platform opencode` | `.opencode/` | `AGENTS.md` |
| **Codex CLI** | The model of the Codex session | `bash scripts/launchme.sh --platform codex-cli` | `.codex/` + `.agents/skills/` | `AGENTS.md` |

Each agent declares a tier (`low`, `mid` or `high`) that the adapter of the platform maps to one of the models of this table. On Codex CLI a tier chooses only the reasoning effort. To keep the content of your notes on your machine, run the Crew on a local model in Claude Code, Codex CLI or OpenCode (see [docs/local-llms.md](docs/local-llms.md)).

On Windows, Codex CLI is best run inside WSL (see [docs/codex-cli.md](docs/codex-cli.md) and [docs/codex-migration.md](docs/codex-migration.md)).

### Reliability and vault safety

- **Vault path tokenization**: agents resolve folder paths through `Meta/vault-map.md` rather than hardcoded PARA names. Existing vaults keep their own layout and pure Markdown folders work without Obsidian.
- **Cascading-error detection and rollback**: Sorter tags moved notes with `confidence` (`high`, `medium` or `low`) and `previous_location` in frontmatter and logs actions in `Meta/agent-log.md`. Connector holds back on linking `confidence: low` notes until you confirm them. During weekly audits, Librarian checks recent moves and offers direct rollback.
- **Searchable frontmatter summaries**: Scribe writes `summary`, `topics` and `related_areas` on new public notes and Librarian can backfill existing ones in batches. Seeker queries these fields before full-text grep. Notes marked `private: true` (or inside private folders) never receive LLM summaries and are matched only by filename, tags and manual summaries.
- **Automated tests and skill evals**: `bash tests/run.sh` runs unit tests for all four adapters, Claude snapshot regression checks and deterministic multilingual trigger evals across all 14 skills in `tests/evals/`.

---

## Integrations and updating

- **Email and calendar (optional)**: Postman uses [Google Workspace CLI](docs/gws-setup-guide.md) (`gws`) for Gmail and Google Calendar, [Hey CLI](https://github.com/basecamp/hey-cli) (`hey`) for Hey.com or read-only MCP connectors installed by `launchme.sh`. All other agents work locally with no external accounts.
- **Apple Contacts (optional, macOS)**: `/contact-sync` uses `@griches/apple-contacts-mcp` in the MCP config of your platform.
- **Mobile access (Claude Code)**: control your local vault from your phone through Claude Code Remote Control ([docs/mobile-access.md](docs/mobile-access.md)).
- **Updating**:

```bash
cd /path/to/your-vault/My-Brain-Is-Full-Crew
git pull
bash scripts/updateme.sh
```

`updateme.sh` detects the installed platform automatically, refreshes only changed core files and leaves your vault notes and custom agents untouched.

---

## Disclaimers, contributing and license

> **Personal use and disclaimers**: this software is for personal use on your own data and is provided without warranty. Back up your vault before running automated workflows. By using it you agree to [TERMS_OF_USE.md](TERMS_OF_USE.md) and [docs/DISCLAIMERS.md](docs/DISCLAIMERS.md).

**Contributing**: pull requests, bug reports and prompt improvements are welcome (see [CONTRIBUTING.md](CONTRIBUTING.md)). Note that we do not accept agents or skills in regulated or high-risk domains such as medical, psychological, financial or legal advice.

**License**: MIT ([LICENSE](LICENSE)).

<p align="center">
  <a href="docs/getting-started.md"><strong>Getting Started</strong></a> · <a href="docs/examples.md"><strong>Examples</strong></a> · <a href="docs/vault-mapping.md"><strong>Vault Mapping</strong></a> · <a href="docs/codex-cli.md"><strong>Codex Guide</strong></a> · <a href="docs/agents/architect.md"><strong>Agent Docs</strong></a> · <a href="CONTRIBUTING.md"><strong>Contributing</strong></a>
</p>
