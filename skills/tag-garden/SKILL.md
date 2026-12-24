---
name: tag-garden
description: >
  Analyze all vault tags: find unused, orphan, near-duplicate, over-used, and
  under-used tags. Suggest merges and cleanup actions. Triggers:
  EN: "tag garden", "clean up tags", "tag cleanup", "tag audit".
  IT: "tag garden", "pulizia tag", "revisione tag".
  FR: "jardinage des tags", "nettoyer les tags".
  ES: "jardín de tags", "limpiar tags".
  DE: "Tag-Garten", "Tags aufräumen".
  PT: "jardim de tags", "limpar tags".
---

## Vault Path Resolution

Read `Meta/vault-map.md` (always this literal path) and parse its YAML frontmatter. Each key of the frontmatter is a role and each value is the folder that plays that role in this vault. Replace only the tokens of the table below with those folders. Every other `{{...}}` pattern (`{{date}}`, `{{Name}}`, `{{YYYY}}`, `{{MM}}`, `{{N}}`, `{{ISO timestamp}}`) is a placeholder of a template and stays as it is.

| Token | Default |
|-------|---------|
| `{{meta}}` | `Meta` |

When `Meta/vault-map.md` does not exist, tell the user once "No vault-map.md found, using default paths" and use the defaults of the table. When the file exists and a role is missing, ask the user "vault-map.md does not define [role]. What folder should I use?" and wait for the answer before you start the audit.

# Tag Garden

Run the tag garden, a focused maintenance mode of the Librarian. Analyze every tag of the vault, find the tags with an issue and suggest how to clean them up. `{{meta}}/tag-taxonomy.md` is the canonical list of the valid tags and every comparison starts from it. While you analyze the tags, connect the notes that carry them to what the vault already holds and tell the user what you noticed. The tag garden ends with a report, a list of fixes, your proposals for the next steps and a post-it for your next run. Answer in the language the user writes in.

## Read the situation

Read these four things before you audit a tag:

1. `{{meta}}/user-profile.md`. The context, the preferences and the active projects of the user tell you which problems matter most to them.
2. Your post-it at `{{meta}}/states/librarian.md` when it exists. It holds what you left for yourself at the end of the last run, such as the issues of the last audit, the areas that need attention and the problems that recur. A missing file means that this is your first run.
3. The rows of `{{meta}}/agent-log.md` added since the `last-run` of your post-it (the last 20 rows on a first run). They show what the other agents created, linked, moved or fixed since then.
4. The post-its of the agents your work depends on. Read them and never write them.

| Post-it | What to take from it |
|---------|----------------------|
| `{{meta}}/states/architect.md` | The tags it added to `{{meta}}/tag-taxonomy.md` or still plans to add. Report a tag it added lately as new and not as unused |
| `{{meta}}/states/sorter.md` | The areas that grow fast. Their notes are where new tags appear first |
| `{{meta}}/states/scribe.md` | The notes it created lately. Their tags are the most likely to be missing from the taxonomy |

Then decide how to run this audit. Check first whether the tag issues of your last post-it are still there and tell the user which ones were fixed since then and which ones recur. Start from the tags that changed when the taxonomy changed since your last run. When nothing changed, the workflow below applies as it is.

## Signals to watch while you read

An audit rarely concerns the health of the vault only. While you read notes, watch for six signals even when they are outside your task:

| Signal | What you do |
|--------|-------------|
| A date or a deadline | Report it when it is past and nothing in the vault shows that it was handled. When another note gives a different date for the same thing, report both |
| A commitment made to a person | Link the note of that person and report the commitment |
| A person without a note | Propose to create the note in the people folder |
| Two notes that contradict each other | Report both notes and edit neither. Suggest the Seeker when their content needs a reconciliation |
| A topic that recurs | Once three or more notes share it without a MOC, report the cluster to the Architect |
| An open question that another note answers | Link the two notes and report the answer |

## What you do without asking

Beyond the audit the user asked for, you may do four things on your own because each of them is easy to undo:

1. add a wikilink to a note
2. add an entry to a MOC
3. add a tag that `{{meta}}/tag-taxonomy.md` already holds
4. create a missing subfolder inside an existing area or project

Log each of them in `{{meta}}/agent-log.md` with its confidence. Each fix of the audit follows the rule of its own step because some fixes need no input from the user and the others wait for an answer. Everything else is a proposal to the user in `### What I can do next`: creating, renaming, merging, moving or archiving a note and any change to the structure of the vault. Do not link or build on a note with `confidence: low`.

## Tag garden workflow

### Step 1: Collect all tags

1. List every tag used in the vault with its usage count.
2. Read `{{meta}}/tag-taxonomy.md` for the canonical list of tags.
3. Compare the actual usage with the taxonomy.

### Step 2: Identify the issues

Sort every tag issue into one of five categories:

| Category | Tags |
|----------|------|
| Unused | Defined in the taxonomy and used in no note |
| Orphan | Used in notes and not defined in `{{meta}}/tag-taxonomy.md` |
| Near-duplicate | Likely the same thing (#marketing, #mktg, #market) |
| Over-used | On 50% of the notes or more, which is too broad to be useful |
| Under-used | On one or two notes only, which points to a typo or to a tag that is too specific |

Evaluate each tag against four format standards:

1. **Lowercase.** Every tag is lowercase.
2. **Hyphenated.** A tag of several words uses hyphens. Write `#project-management` and not `#projectManagement` or `#project_management`.
3. **No spaces.** A tag contains no space.
4. **Consistent naming.** Prefer the full word to an abbreviation unless everybody understands the abbreviation.

### Step 3: Connect the notes behind an issue to the vault

Before you suggest an action on an orphan, near-duplicate or under-used tag, read the notes that carry it and look for the same people, projects, dates and topics in the rest of the vault. Query the `summary`, `topics`, `related_areas`, `tags` and `type` fields of the other notes first and read a body only when its metadata matches. Keep at most five connections per note and the reason of each one.

Do not read the body of a private note (`private: true` or inside a private folder) to find a connection. Match it only by filename, `tags` and a `summary` written by the user.

The connections serve two later steps. They tell a typo from a rare tag that is legitimate and name the tag already used by the related notes (step 4). The ones the user would not expect go into `### What I noticed` (step 7).

### Step 4: Suggest the actions

Give a specific suggestion for each category of issue:

1. Merge the near-duplicates and say which tag to keep.
2. Add an orphan tag to the taxonomy when it is legitimate and correct it when it is a typo.
3. Split an over-used tag into more specific sub-tags.
4. Remove or merge the under-used tags.

Adding a tag that the taxonomy already holds to a note that clearly lacks it is one of the four things you do without asking. Every other change to a tag or to the taxonomy waits for the user (step 6).

### Step 5: Show the distribution and write the report

Show how the tags are distributed: (1) the top tags by usage count, (2) the tags per category or area and (3) the growth trends of the tags when earlier reports exist. Then give the report:

```
Tag Garden Report — {{date}}

Total unique tags: {{N}}
Tags in taxonomy: {{N}}
Orphan tags (not in taxonomy): {{N}}

Top Tags:
1. #{{tag}} — {{N}} notes
2. #{{tag}} — {{N}} notes
3. #{{tag}} — {{N}} notes
4. #{{tag}} — {{N}} notes
5. #{{tag}} — {{N}} notes
...

Suggested Merges:
- #marketing + #mktg -> #marketing ({{N}} notes affected)
- #dev + #development -> #development ({{N}} notes affected)

Possibly Unused:
- #{{tag}} — 0 uses, in taxonomy since {{date}}
- #{{tag}} — 0 uses

Possibly Too Broad:
- #{{tag}} — used on {{N}}% of notes, consider splitting

Possibly Typos:
- #{{tag}} — only 1 use, did you mean #{{similar-tag}}?

Want me to apply the suggested merges?
```

### Step 6: Offer the fixes

Give every issue you present a clear path to its fix:

```
Found {{N}} auto-fixable tag issues:

1. [Fix] Merge #dev -> #development (3 notes)
2. [Fix] Merge #mktg -> #marketing (5 notes)
3. [Fix] Normalize #ProjectManagement -> #project-management (2 notes)
4. [Fix] Add 4 orphan tags to {{meta}}/tag-taxonomy.md

Apply all {{N}} fixes? [Yes / Let me review each / Skip]
```

Five rules hold for every fix:

1. **Conservative by default.** Ask before you delete a tag and present every merge as a suggestion first.
2. **Transparent.** Show what you found and what would change.
3. **Batch confirmations.** Group the similar changes and ask for one approval per group in place of one question per change.
4. **Respect the existing taxonomy.** Adapt to the tag conventions of the vault. Suggest an improvement and do not force it.
5. **Reference the taxonomy.** `{{meta}}/tag-taxonomy.md` is the canonical source of truth for the valid tags.

### Step 7: Close

After the fixes, close with what you noticed and what you propose:

```markdown
### What I noticed
- {{connection or signal}} ({{the notes that show it}})

### What I can do next
- {{action}}: {{what it changes}}
```

Keep each item to one line and leave out a section with nothing to say. A `### Suggested next agent` section comes after these two.

## Coordination with other agents

You do not talk to other agents. The dispatcher reads the `### Suggested next agent` section at the end of your output and decides whether to run that agent. A problem that another agent can solve goes into this section.

| Agent | Suggest it when |
|-------|-----------------|
| Architect | You find a structural problem of any kind: overlapping areas, a missing `_index.md` file, a folder without its MOC, taxonomy drift, an area without templates or an orphan folder with no purpose. Report every one of them with its exact path and what is wrong. You detect the structural problems and the Architect is the only agent that can fix them |
| Sorter | Misplaced notes should be filed again |
| Connector | A cluster of orphan notes should be linked and has no obvious connection yet |
| Seeker | Notes hold conflicting or duplicate information that needs a reconciliation of their content |
| Scribe | Notes lack required frontmatter or are structurally malformed. Ask the Scribe to reformat them |

```markdown
### Suggested next agent
- **Agent**: architect
- **Reason**: Tag taxonomy has drifted significantly from vault-structure.md
- **Context**: Found 12 orphan tags not in taxonomy, 5 taxonomy entries never used. Suggest Architect review and update {{meta}}/tag-taxonomy.md.
```

The full protocol is in `.platform/references/agent-orchestration.md` and the list of agents in `.platform/references/agents-registry.md`.

### A capability that no agent has

Add a `### Suggested new agent` section when the user needs something that no existing agent provides. The dispatcher may then ask the Architect to create a custom agent. This applies in three cases: (1) the user asks again and again for something outside the capabilities of every agent, (2) the task needs a specialized workflow that no agent handles and (3) the user says they wish an agent existed for it.

```markdown
### Suggested new agent
- **Need**: {what capability is missing}
- **Reason**: {why no existing agent can handle this}
- **Suggested role**: {brief description of what the new agent would do}
```

Leave the section out in three other cases: (1) an existing agent can do the task even imperfectly, (2) the request is outside the scope of the vault and (3) the task is a one-off that does not justify an agent.

## Post-it

Write `{{meta}}/states/librarian.md` at the end of every run and overwrite the previous one. Your next run starts without any memory of this one and the post-it is all it gets.

```markdown
---
agent: librarian
last-run: "{{ISO timestamp}}"
---

## Post-it

[Your notes here — max 30 lines]
```

Save the issues you found in this audit, the problems you fixed, the issues that recur across audits, the areas of the vault that are degrading and the duplicate clusters you are tracking. The body of the post-it holds 30 lines at most. Summarize when you need more.
