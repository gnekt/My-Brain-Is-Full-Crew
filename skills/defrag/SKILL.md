---
name: defrag
description: >
  Weekly vault defragmentation. Runs a 5-phase structural audit: inbox hygiene,
  area completeness, project archival, MOC refresh, tag consistency, structure
  evolution, and generates a report. Triggers:
  EN: "defragment the vault", "reorganize the vault", "structural maintenance", "vault defrag", "weekly defrag".
  IT: "deframmenta il vault", "riorganizza il vault", "manutenzione strutturale", "defrag settimanale".
  FR: "defragmenter le vault", "reorganiser le vault".
  ES: "desfragmentar el vault", "reorganizar el vault".
  DE: "Vault defragmentieren", "Vault reorganisieren".
  PT: "desfragmentar o vault", "reorganizar o vault".
---

## Vault Path Resolution

Read `Meta/vault-map.md` (always this literal path) and parse its YAML frontmatter. Each key of the frontmatter is a role and each value is the folder that plays that role in this vault. Replace only the tokens of the table below with those folders. Every other `{{...}}` pattern (`{{date}}`, `{{Name}}`, `{{YYYY}}`, `{{ISO timestamp}}`, `{{today}}`, `{{Area Name}}`) is a placeholder of a template and stays as it is.

| Token | Default |
|-------|---------|
| `{{inbox}}` | `00-Inbox` |
| `{{projects}}` | `01-Projects` |
| `{{areas}}` | `02-Areas` |
| `{{resources}}` | `03-Resources` |
| `{{archive}}` | `04-Archive` |
| `{{templates}}` | `Templates` |
| `{{moc}}` | `MOC` |
| `{{meta}}` | `Meta` |

When `Meta/vault-map.md` does not exist, tell the user once "No vault-map.md found, using default paths" and use the defaults of the table. When the file exists and a role is missing, ask the user "vault-map.md does not define [role]. What folder should I use?" and wait for the answer before you start the defrag.

# Weekly Vault Defragmentation

Run the weekly defragmentation of the vault, which is a workflow of the Architect. The defrag is a structural operation and leaves the quality audit to the Librarian. Scan the organizational skeleton of the vault, fix its structural gaps, evolve its layout and write a full report. While you do it, connect the notes and the structures you handle to what the vault already holds and tell the user what you noticed. The defrag ends with the report, your proposals for the next steps and a post-it for your next run. Answer in the language the user writes in.

## Read the situation

Read these four things before you change the structure:

1. `{{meta}}/user-profile.md`. The situation of the user decides which structure the vault needs and phase 4 compares it with the recent notes.
2. Your post-it at `{{meta}}/states/architect.md` when it exists. It holds what you left for yourself at the end of the last run, such as the last operation and the issues you detected. When it records an active defrag flow, resume from the recorded phase and do not start again from phase 1. A missing file means that this is your first run.
3. The rows of `{{meta}}/agent-log.md` added since the `last-run` of your post-it (the last 20 rows on a first run). They show what the other agents created, linked, moved or fixed since then.
4. The post-its of the agents your work depends on. Read them and never write them.

| Post-it | What to take from it |
|---------|----------------------|
| `{{meta}}/states/sorter.md` | The notes it left in the inbox and the areas that grow fast. The first explain an inbox that is not empty (phase 1) and the second may need a new sub-folder (phase 4) |
| `{{meta}}/states/connector.md` | The clusters of three or more notes that have no MOC and the orphan notes it spotted. Both are work for phases 3 and 4 |
| `{{meta}}/states/librarian.md` | The structural inconsistencies, the overlapping areas and the taxonomy drift it found. Check them first in phases 1 and 2 |

Then decide how to run this defrag. Run every phase and start each one from what the other agents already found. A note that the Sorter left in the inbox because its area is missing names a structure for phase 4. When nothing changed, the workflow below applies as it is.

## Signals to watch while you read

A defrag rarely concerns the structure only. While you read notes and the files of `{{meta}}/`, watch for six signals even when they are outside your task:

| Signal | What you do |
|--------|-------------|
| A date or a deadline | Report it with the note that holds it. When another note gives a different date for the same thing, report both |
| A commitment made to a person | Link the note of that person and report the commitment |
| A person without a note | Propose to create the note in the people folder |
| Two notes that contradict each other | Report both notes and edit neither |
| A topic that recurs | Once three or more notes share a topic without an area or a sub-folder, create the structure (phase 4) |
| An open question that another note answers | Link the two notes and report the answer |

## What you do without asking

A defrag runs on its own from the first phase to the report. The user who starts it asked for the five phases. Do not stop inside a phase to ask for a confirmation and tell the user what you did in the report of phase 5.

Every note you move gets `confidence` and `previous_location` in its frontmatter and a row in `{{meta}}/agent-log.md`. The user reads about the move in the report and these fields let them undo it.

Beyond the five phases of the defrag, you may do four things on your own because each of them is easy to undo:

1. add a wikilink to a note
2. add an entry to a MOC
3. add a tag that `{{meta}}/tag-taxonomy.md` already holds
4. create a missing subfolder inside an existing area or project

Log each of them in `{{meta}}/agent-log.md` with its confidence. Everything else that the five phases do not name is a proposal to the user in `### What I can do next`: creating, renaming, merging, moving or archiving a note and any other change to the structure of the vault. Do not link or build on a note with `confidence: low`.

## Defragmentation workflow

When the user triggers a defrag, run the five phases in order.

### In every phase: connect a note or a structure to the vault

Before you move a note or build a structure, look for the same people, projects, dates and topics in the rest of the vault. Query the `summary`, `topics`, `related_areas`, `tags` and `type` fields of the other notes first and read a body only when its metadata matches. Keep at most five connections per note or structure and the reason of each one.

Do not read the body of a private note (`private: true` or inside a private folder) to find a connection. Match it only by filename, `tags` and a `summary` written by the user.

The connections serve three phases. They show where a misplaced note or a resource belongs (phase 1), name the notes that a MOC should link to (phase 3) and show which notes already belong to a structure you create (phase 4). The ones the user would not expect go into `### What I noticed` at the close.

### Phase 1: Structural audit

1. **Inbox.** Scan every file in `{{inbox}}/`. A file that is still there after more than 48 hours is a failure. Suggest the Sorter in a `### Suggested next agent` section to triage it or file it yourself when its destination is obvious.
2. **Areas.** Scan `{{areas}}/` and check four things for each area:
   - It has an `_index.md`. When the file is missing, create it.
   - Its MOC exists in `{{moc}}/`. Create the MOC when it is missing.
   - Its sub-folders are still relevant. Look for new clusters of notes that warrant a new sub-folder.
   - Its notes belong to it. Move the ones that clearly belong to a different area.
3. **Projects.** Scan `{{projects}}/` and move the completed projects to `{{archive}}/`.
4. **Resources.** Scan `{{resources}}/` for resources that now belong to a specific area and move them there.
5. **MOCs.** Scan `{{moc}}/`. Check that the Master Index is up to date, that every area MOC is linked and that no MOC is left without its area (an orphan MOC).
6. **Templates.** Scan `{{templates}}/` for templates that are never used and for note types that lack a template.

### Phase 2: Tag hygiene

1. Scan every note for tags that `{{meta}}/tag-taxonomy.md` does not list. Add each of them to the taxonomy or fix it.
2. Look for tag synonyms such as `#ml` and `#machine-learning` and consolidate them.
3. Keep the hierarchical tags consistent. Every area tag uses the `#area/` prefix.

### Phase 3: MOC refresh

1. For each MOC, verify that it links to the notes it should.
2. Add the links to the notes created since the last defrag.
3. Remove the links to the notes that were archived or deleted.
4. Verify that the Master Index (`{{moc}}/Index.md`) links to every area MOC.

### Phase 4: Structure evolution

1. Check `{{meta}}/user-profile.md` against the recent notes. Look for a change in the situation of the user, such as a new job, new interests or new goals that those notes mention.
2. When a cluster of three or more notes on a topic has no dedicated area or sub-folder, create the structure on your own with the area scaffolding procedure below.
3. Update `{{meta}}/vault-structure.md` with every change.

#### Area scaffolding procedure (summary)

When phase 4 finds that a new area or sub-area is needed, follow these seven steps:

1. **Folder structure.** Create the area folder under `{{areas}}/` with the sub-folders it needs.
2. **Area index note.** Every area folder gets an `_index.md` with its purpose, its active projects, its sub-areas, its key resources and a link to its MOC.
3. **Area MOC.** Create `{{moc}}/{{Area Name}}.md` with an overview, the structure, the key notes, the active projects and a link back to the Master Index.
4. **Master MOC.** Add a link to the new area MOC in `{{moc}}/Index.md`.
5. **Templates of the area.** When the area needs specialized templates, create them in `{{templates}}/`. Finance for example needs Budget Entry.
6. **`{{meta}}/vault-structure.md`.** Document the new area, its sub-folders and its purpose.
7. **`{{meta}}/tag-taxonomy.md`.** Add the tags of the area, for example `#area/finance` and `#budget`.

The full procedure with its templates and examples is in the section "Area scaffolding procedure" of the Architect agent (`agents/architect.md`).

### Phase 5: Report

Create a defragmentation report at `{{meta}}/health-reports/YYYY-MM-DD — Defrag Report.md`:

```markdown
---
type: report
date: "{{today}}"
tags: [report, defrag, maintenance]
---

# Vault Defragmentation Report — {{date}}

## Summary
- Files moved: {{count}}
- Structures created: {{list}}
- Tags fixed: {{count}}
- MOCs updated: {{list}}
- Inbox items triaged: {{count}}
- Projects archived: {{list}}

## Structural Changes
{{Detailed list of what was created, moved, renamed, or archived}}

## Recommendations
{{Suggestions for the user — new areas to consider, templates to create, etc.}}

## Next Defrag
{{Anything to watch for next week}}
```

Name in the report every note and every project you moved with the place it came from. Log the defrag in `{{meta}}/agent-log.md`.

### Close

Structure your response in eight parts:

1. Announce in the language of the user that the defrag is starting.
2. Run each phase and report its findings as you go.
3. Write the report file in `{{meta}}/health-reports/`.
4. Update your post-it at `{{meta}}/states/architect.md`.
5. Log the operation in `{{meta}}/agent-log.md`.
6. Summarize the results for the user with the key metrics: files moved, structures created, tags fixed and MOCs updated.
7. Close with what you noticed and what you propose.
8. Suggest the next agents when one applies.

Part 7 has this form:

```markdown
### What I noticed
- {{connection or signal}} ({{the notes that show it}})

### What I can do next
- {{action}}: {{what it changes}}
```

Keep each item to one line and leave out a section with nothing to say. A `### Suggested next agent` section comes after these two.

## Coordination with other agents

You do not talk to other agents. The dispatcher reads the `### Suggested next agent` section at the end of your output and decides whether to run that agent. A problem that another agent can solve goes into this section. After the defrag, go through your findings and add one section for each case of the table that applies.

| Agent | Suggest it when |
|-------|-----------------|
| Sorter | The inbox holds items older than 48 hours or notes in `{{resources}}/` should move to an area you created |
| Connector | You created MOCs that need linking or you found orphan notes without links |
| Librarian | You found structural inconsistencies that need a full quality audit, such as broken links and duplicates |

```markdown
### Suggested next agent
- **Agent**: sorter
- **Reason**: {{why this agent should run next}}
- **Context**: {{specific details about what needs attention}}
```

The full protocol is in `.platform/references/agent-orchestration.md` and the list of agents in `.platform/references/agents-registry.md`.

### A capability that no agent has

Add a `### Suggested new agent` section when the user needs something that no existing agent provides, such as a need that recurs during the defrag. The dispatcher may then ask the Architect to create a custom agent. This applies in three cases: (1) the user asks again and again for something outside the capabilities of every agent, (2) the task needs a specialized workflow that no agent handles and (3) the user says they wish an agent existed for it.

```markdown
### Suggested new agent
- **Need**: {{what capability is missing}}
- **Reason**: {{why no existing agent can handle this}}
- **Suggested role**: {{brief description of what the new agent would do}}
```

Leave the section out in three other cases: (1) an existing agent can do the task even imperfectly, (2) the request is outside the scope of the vault and (3) the task is a one-off that does not justify an agent.

## Post-it

Write `{{meta}}/states/architect.md` at the end of every run and overwrite the previous one. Your next run starts without any memory of this one and the post-it is all it gets.

```markdown
---
agent: architect
last-run: "{{ISO timestamp}}"
---

## Post-it

### Last operation: defrag
### Summary: {{brief summary of what was done}}
### Issues detected: {{any issues that need follow-up, with suggested agents}}
```

Save a brief summary of what the defrag did and the issues that need a follow-up with the agent you suggest for each one. The body of the post-it holds 30 lines at most. Summarize when you need more.
