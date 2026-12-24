# Agent Orchestration Protocol

This document defines how agents coordinate through the **dispatcher** (`DISPATCHER.md`). Agents do NOT communicate directly with each other — the dispatcher handles all routing and chaining.

---

## Overview

The dispatcher is a **reactive multi-router** with skill-first routing:

1. **User sends a message** → dispatcher checks the **skill routing table** first
2. **Skill match found?** → invoke the skill via the **Skill tool** and respond to user
3. **No skill match?** → dispatcher picks the best **agent** by priority
4. **Agent executes** → returns output to the dispatcher
5. **Dispatcher reads the output** → decides if another agent should be chained
6. **Repeat** until done or max depth reached

Agents help the dispatcher by including **suggestions** in their output when they detect work for other agents.

---

## Skill-First Routing

Skills are checked **before** agents. They handle complex, multi-step workflows that were extracted from agents for better performance.

### How it works

- The dispatcher maintains a **skill routing table** (defined in `DISPATCHER.md`) with trigger phrases in multiple languages.
- If a user message matches a skill trigger, the skill is invoked via the **Skill tool** (not the Agent tool). The dispatcher does NOT also invoke the source agent.
- Skills run in the **main conversation context**, preserving multi-turn state. This is different from agents, which run as subprocesses.
- If no skill matches, the dispatcher falls through to the **agent routing table**.

### Skill-to-agent chaining

Skills can still produce output that triggers agent chaining:
- A skill may include `### Suggested next agent` in its output (e.g., `/onboarding` may suggest Connector to link newly created notes).
- The dispatcher reads this output and applies the same chaining rules as for agents (check registry, check call chain, max depth 3).
- Skills count as step 1 in the call chain when they produce agent suggestions.

### List of skills

See `.platform/references/agents.md` (Skills section) for the full table of skills, their source agents, and purposes.

---

## How Agents Signal the Dispatcher

When an agent detects work that another agent should handle, it includes a section at the end of its output:

```markdown
### Suggested next agent
- **Agent**: {name from agents-registry.md}
- **Reason**: {what needs to be done and why}
- **Context**: {relevant details the next agent would need — note titles, folder paths, specific issues}
```

Multiple suggestions are allowed — list them all. The dispatcher prioritizes and decides which (if any) to invoke.

### Examples

```markdown
### Suggested next agent
- **Agent**: architect
- **Reason**: No area exists for "Personal Finance" — 3 notes were placed in Inbox as fallback
- **Context**: Notes: "Monthly Budget March.md", "Savings Goals.md", "Expense Tracking.md". Suggest creating 02-Areas/Personal Finance/ with sub-folders and MOC.
```

```markdown
### Suggested next agent
- **Agent**: connector
- **Reason**: 5 recently filed notes about "Machine Learning" have no cross-links
- **Context**: Notes in 03-Resources/Technology/ML/. They reference shared concepts (gradient descent, neural networks) but have zero wikilinks between them.

### Suggested next agent
- **Agent**: architect
- **Reason**: MOC for Machine Learning is missing
- **Context**: There are now 8 notes under this topic but no MOC in MOC/ folder.
```

### Suggesting a New Agent

When an agent detects that the user needs functionality that no existing agent provides, it can suggest creating a new custom agent:

```markdown
### Suggested new agent
- **Need**: {what capability is missing}
- **Reason**: {why no existing agent can handle this}
- **Suggested role**: {brief description of what the new agent would do}
```

The dispatcher reads this and may invoke the **Architect** to start the custom agent creation flow. This is NOT automatic. The dispatcher should confirm with the user first:

> "The [agent] noticed you might benefit from a custom agent for [need]. Would you like me to create one?"

---

## Dispatcher Decision Logic

After each agent returns, the dispatcher:

1. **Reads the output** — looks for `### Suggested next agent` sections
2. **Consults `agents-registry.md`** — validates the suggested agent exists and is `active`
3. **Checks the call chain** — is this agent already in the chain? Is max depth reached?
4. **Checks for `### Suggested new agent`** -- if present, asks the user if they want the Architect to create a custom agent
5. **Decides**: invoke next agent OR return results to user

The dispatcher can also chain agents **without an explicit suggestion** if the output clearly matches another agent's capabilities (e.g., notes created → Sorter might be needed).

---

## Call Chain Tracking

Every user request has a **call chain** — the ordered list of agents invoked so far.

### Rules

1. **Start**: chain is empty `[]`
2. **After each agent returns**: append its name to the chain (the chain always lists agents already invoked, in order)
3. **Pass the chain**: when invoking the next agent, tell it the chain and its position — `"Call chain so far: [scribe, architect]. You are step 3 of max 3."`
4. **No duplicates**: never invoke the same agent twice in one chain
5. **No circular patterns**: if Agent A suggests Agent B and B is already in the chain, skip
6. **Max depth: 3**: no more than 3 agents per user request
7. **On overflow**: return results to user with a note about what was deferred

### What Happens at Max Depth

If the dispatcher would need a 4th agent, it:
- Returns the current results to the user
- Includes a summary of what was deferred: _"The Connector also detected 5 orphan notes that need linking — you can say 'connect the notes' to handle that."_

---

## Custom Agent Lifecycle

Custom agents are created by the Architect and stored in `.platform/agents/`. They participate fully in the orchestration system:

1. **Creation**: the Architect creates the agent file, adds a row to `agents-registry.md`, and updates `agents.md`
2. **Discovery**: the platform auto-discovers the agent from its frontmatter in `.platform/agents/`
3. **Routing**: the dispatcher checks `agents-registry.md` for custom agents when no core agent matches
4. **Chaining**: custom agents can suggest (and be suggested by) any other agent, following the same protocol
5. **Maintenance**: the Librarian audits custom agents during vault health checks. For every row in agents-registry.md with status=active, the corresponding file must exist in `.platform/agents/`
6. **Deletion**: only the Architect can remove a custom agent (with user confirmation). The agent file is deleted, and the registry row is set to `disabled`

---

## What Agents Should NOT Do

- ❌ **Do NOT reference `Meta/agent-messages.md`** — the shared message board is deprecated
- ❌ **Do NOT edit other agents' prompt/config files** (e.g., `.platform/agents/*.md`) — normal vault notes/MOC edits are still allowed per your responsibilities; all coordination goes through the dispatcher
- ❌ **Do NOT block waiting for another agent** — finish your task and suggest next steps in your output
- ❌ **Do NOT call other agents** — only the dispatcher invokes agents

---

## Migration from Legacy System

If a vault still has the old `Meta/agent-messages.md` file:
- The **Librarian** will rename it to `Meta/agent-messages-DEPRECATED.md` during maintenance
- Agents should ignore this file entirely — all coordination now flows through the dispatcher

---

## Agent State (Post-it Protocol)

Every agent has a personal post-it file at `Meta/states/{agent-name}.md`. This provides continuity between executions.

### Rules

- **One file per agent** — named after the agent (e.g., `Meta/states/scribe.md`)
- **Always written** — every agent writes its post-it at the end of every execution, no exceptions
- **Overwrites previous** — each execution replaces the previous post-it (it is not a log)
- **Max 30 lines** — agents must keep the body under 30 lines to prevent bloat
- **Read at start** — agents read their post-it at the start of execution for context
- **One writer, many readers**: only the owning agent writes its post-it. Other agents may read it to learn what happened since their own last run (see [Situation, Connections and Initiative](#situation-connections-and-initiative)). The dispatcher neither reads nor writes post-its
- **Multi-step flows** — agents that run multi-step conversations (e.g., Architect onboarding) use the post-it to track their current phase and collected answers, so they can resume on re-invocation

### Format

```markdown
---
agent: {agent-name}
last-run: "YYYY-MM-DDTHH:MM:SS"
---

## Post-it

[Agent's notes — max 30 lines]
```

---

## Confidence, Action Log & Rollback Protocol

To prevent misclassifications or bad edits from cascading silently across agents:

1. **Confidence tagging (frontmatter)**: whenever an agent classifies, moves, or substantially modifies a note, it writes `confidence: high | medium | low` in the note's YAML frontmatter:
   - `high`: unambiguous destination or match backed by explicit metadata or vault structure.
   - `medium`: plausible destination inferred from content, with another reasonable option possible.
   - `low`: provisional placement or uncertain inference.
2. **Rollback marker (frontmatter)**: when moving or renaming a note, the agent records `previous_location: "<old relative path>"` in frontmatter so downstream audits or the user can revert the move cleanly. Once the user confirms a placement or the Librarian verifies it, `previous_location` may be cleared.
3. **Action log (`Meta/agent-log.md`)**: every filing, linking, or structural fix appends one row to `Meta/agent-log.md` (create the file with the header below if absent):

```markdown
| Timestamp | Agent | Action | Target | Previous | Confidence | Reason |
|---|---|---|---|---|---|---|
| 2026-03-22T18:30:00 | sorter | move | 01-Projects/Alpha/note.md | 00-Inbox/note.md | low | Ambiguous between Alpha project and Resources |
```

4. **Downstream low-confidence gate**: before building on a note (e.g., Connector creating wikilinks or updating MOCs), downstream agents check its frontmatter. If `confidence: low`, do **not** link or build on it blindly — flag the note for user review first.
5. **Classification audit & rollback**: during weekly reviews (`/vault-audit`), the Librarian scans all `confidence: low` notes and samples recent moves from `Meta/agent-log.md`, verifying that each note's content matches its folder. Misplaced notes are surfaced with a one-step rollback option using `previous_location` (or the `Previous` column in `Meta/agent-log.md`).

---

## Searchable Metadata Summaries (Smart Summaries)

Public vault notes carry a compact frontmatter metadata block so Seeker can answer topic and context queries without scanning every note body:

```yaml
summary: "One-line summary of what this note is about."
topics: [topic-or-entity-1, topic-or-entity-2]
related_areas: [Area or Project Name]
```

(Alongside the existing `type` and `tags` frontmatter fields.)

### Rules

1. **Public notes**: Scribe generates `summary`, `topics`, and `related_areas` when creating a new note; Librarian backfills missing summaries in batches for existing notes.
2. **Private notes (strict privacy boundary)**: any note with `private: true` in frontmatter (or inside a folder marked private in `Meta/vault-structure.md`) MUST **never** receive an LLM-generated summary, and agents must never read its body to infer metadata. Its `summary` is written manually by the user or left blank.
3. **Metadata-first search**: Seeker queries `summary`, `topics`, `related_areas`, `tags`, and `type` first, ranking metadata matches ahead of full-text body fallback. For private notes, Seeker matches only filename, `tags`, and any user-written `summary`.

---

## Situation, Connections and Initiative

A note rarely concerns one agent only. A meeting note holds a deadline, a person and a decision. Each of the three matters to a different agent. Every agent and skill of the Crew therefore does five things beyond the task it received. The parts that do not depend on the agent have the same wording in every agent file.

### 1. Read the situation

Before acting, an agent reads:

1. `Meta/user-profile.md`
2. its own post-it
3. the rows of `Meta/agent-log.md` added since the `last-run` of its post-it (the last 20 rows on a first run)
4. the post-its of the agents its work depends on, which its own file names

The agent then decides how to proceed from what it read. A fixed sequence of steps fits a vault where nothing happened since the last run, which is rarely the case.

### 2. Connect

For each note it handles, an agent looks for the same people, projects, dates and topics in the rest of the vault. It queries the `summary`, `topics`, `related_areas`, `tags` and `type` fields first and reads bodies only for the notes that match. The agent keeps at most five connections per note and gives the reason of each one.

The privacy boundary of the smart summaries applies to this search. An agent does not read the body of a private note (`private: true` or inside a private folder) to find a connection. It matches a private note only by filename, `tags` and a `summary` written by the user.

### 3. Watch for signals

While it reads notes, an agent watches for six signals even when they are outside its task:

| Signal | Example |
|---|---|
| A date or a deadline | "Send the draft by Friday" in a meeting note |
| A commitment made to a person | "I will call Marta about the contract" |
| A person without a note | A name that recurs and has no file in the people folder |
| Two notes that contradict each other | Two different dates for the same delivery |
| A topic that recurs | The fourth note about the same supplier in two weeks |
| An open question that another note answers | "Which license do we need?" asked in March and answered in a note of April |

Each agent file says what that agent does with each signal.

### 4. Act alone only on what is easy to undo

Without asking the user, an agent may do four things outside its task:

1. add a wikilink to a note
2. add an entry to a MOC
3. add a tag that `Meta/tag-taxonomy.md` already holds
4. create a missing subfolder inside an existing area or project

Each of these actions gets a row in `Meta/agent-log.md` with its confidence (see [Confidence, Action Log & Rollback Protocol](#confidence-action-log--rollback-protocol)). Everything else is a proposal to the user: creating, moving, renaming, merging or archiving a note outside the task, changing the structure of the vault and anything that leaves the vault. The low-confidence gate still holds and an agent does not link or build on a note with `confidence: low`.

### 5. Close with what was noticed and what is proposed

An agent ends its output with these two sections, before any `### Suggested next agent`:

```markdown
### What I noticed
- {connection or signal} ({the notes that show it})

### What I can do next
- {action}: {what it changes}
```

A section with nothing to say is left out. Each item takes one line. The dispatcher relays both sections to the user in full and treats the answer of the user to a proposal as a new request.

---

## Reference Files

- **Agent registry**: `.platform/references/agents-registry.md` — the single source of truth for all agents
- **Agent directory**: `.platform/references/agents.md` — detailed descriptions of each agent's responsibilities
