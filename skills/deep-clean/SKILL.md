---
name: deep-clean
description: >
  Extended vault cleanup: full audit PLUS stale content scan, outdated references,
  content quality review, redundant tags, broken external links, and template compliance. Triggers:
  EN: "deep clean", "deep cleanup", "thorough cleanup", "the vault is a mess".
  IT: "pulizia profonda", "pulizia completa", "il vault è un disastro".
  FR: "nettoyage en profondeur", "le vault est un désordre".
  ES: "limpieza profunda", "el vault es un desastre".
  DE: "Tiefenreinigung", "das Vault ist ein Chaos".
  PT: "limpeza profunda", "o vault está uma bagunça".
---

## Vault Path Resolution

Read `Meta/vault-map.md` (always this literal path) and parse its YAML frontmatter. Each key of the frontmatter is a role and each value is the folder that plays that role in this vault. Replace only the tokens of the table below with those folders. Every other `{{...}}` pattern (`{{date}}`, `{{Name}}`, `{{YYYY}}`, `{{MM}}`, `{{N}}`, `{{ISO timestamp}}`) is a placeholder of a template and stays as it is.

| Token | Default |
|-------|---------|
| `{{inbox}}` | `00-Inbox` |
| `{{projects}}` | `01-Projects` |
| `{{areas}}` | `02-Areas` |
| `{{resources}}` | `03-Resources` |
| `{{archive}}` | `04-Archive` |
| `{{people}}` | `05-People` |
| `{{templates}}` | `Templates` |
| `{{moc}}` | `MOC` |
| `{{meta}}` | `Meta` |

When `Meta/vault-map.md` does not exist, tell the user once "No vault-map.md found, using default paths" and use the defaults of the table. When the file exists and a role is missing, ask the user "vault-map.md does not define [role]. What folder should I use?" and wait for the answer before you start the audit.

# Deep Clean

Run the most thorough maintenance mode of the Librarian. The deep clean runs the full audit of seven phases and adds six passes for stale content, outdated references, content quality, redundant tags, broken external links and template compliance. While you clean, connect the notes with a finding to what the vault already holds and tell the user what you noticed. The deep clean ends with a health report, a list of fixes, your proposals for the next steps and a post-it for your next run. Answer in the language the user writes in.

## Read the situation

Read these four things before you audit a note:

1. `{{meta}}/user-profile.md`. The context, the preferences and the active projects of the user tell you which problems matter most to them.
2. Your post-it at `{{meta}}/states/librarian.md` when it exists. It holds what you left for yourself at the end of the last run, such as the issues of the last audit, the areas that need attention and the problems that recur. A missing file means that this is your first run.
3. The rows of `{{meta}}/agent-log.md` added since the `last-run` of your post-it (the last 20 rows on a first run). They show what the other agents created, linked, moved or fixed since then.
4. The post-its of the agents your work depends on. Read them and never write them.

| Post-it | What to take from it |
|---------|----------------------|
| `{{meta}}/states/sorter.md` | The notes it filed with low confidence and the ones it left in the inbox. The first are the placements you verify |
| `{{meta}}/states/architect.md` | The areas, folders and MOCs it created or still plans. When a structural problem you find is already in its plans, say so in your report |
| `{{meta}}/states/connector.md` | The orphan notes and the clusters it spotted. Include them in your findings on links |
| `{{meta}}/states/scribe.md` | The notes it created lately. They are the most likely to lack a frontmatter field or a summary |

Then decide how to run this audit. Check first whether the issues of your last post-it are still there and tell the user which ones were fixed since then and which ones recur. Give more attention to the parts of the vault that changed since your last run than to the ones nobody touched. When nothing changed, the workflow below applies as it is.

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

## Deep clean workflow

The deep clean runs in two stages. Stage 1 is the full audit of seven phases and stage 2 adds the six deep-clean passes. The fix list comes after stage 2 because it covers the issues of both stages.

### In every phase and pass: connect the notes with a finding to the vault

Before you propose a fix for a note, look for the same people, projects, dates and topics in the rest of the vault. Query the `summary`, `topics`, `related_areas`, `tags` and `type` fields of the other notes first and read a body only when its metadata matches. Keep at most five connections per note and the reason of each one.

Do not read the body of a private note (`private: true` or inside a private folder) to find a connection. Match it only by filename, `tags` and a `summary` written by the user.

The connections serve both stages. They tell a duplicate from a note that only shares its title (phase 2), name the MOC or the notes that an orphan can be linked from (phases 3 and 5), show whether a note that looks stale still matters to active work (passes 1 and 2), name the best target of a merge (pass 3) and go into `### What I noticed` when the user would not expect them (at the close).

### Stage 1: Full audit of seven phases

#### Phase 1: Structural scan

Scan the whole directory structure of the vault:

1. **Folder hierarchy.** Verify that it matches the canonical structure in `{{meta}}/vault-structure.md`.
2. **Orphan folders.** Find the empty directories and the folders outside the expected structure.
3. **Misplaced files.** Find the notes whose location does not fit their `type` frontmatter.
4. **Files outside the structure.** Find what sits in the root of the vault and should be in a folder.

Report the findings:

```
Vault Structure

Folders compliant: {{N}}/{{N}}
Empty folders: {{list}}
Misplaced files: {{N}} notes found in wrong location
```

#### Phase 2: Duplicate detection

Search for duplicate and near-duplicate content of four kinds:

1. **Exact filename matches.** Files with the same name in different folders.
2. **"(updated)" or "(copy)" variants.** Files such as `Note (updated).md`, `Note 2.md` and `Note (1).md`.
3. **Similar content.** Notes whose content overlaps by more than 70% on a quick comparison.
4. **Conflicting versions.** Obsidian sync conflicts such as `Note (conflict).md`.

For each duplicate, read both versions in full and find which one is more recent or more complete from `date`, `updated` and the modification time of the file. Present the comparison to the user:

```
Duplicate found:

A: "Project Plan.md" ({{projects}}/) — modified 2026-03-10, 45 lines
B: "Project Plan (updated).md" ({{projects}}/) — modified 2026-03-18, 62 lines

Analysis: B is more recent and contains all of A's content + 17 new lines.
Recommendation: Keep B, rename to "Project Plan.md", archive A.
```

Ask the user to confirm before you merge or delete anything.

#### Phase 3: Link integrity

Audit every wikilink of the vault for four problems:

1. **Broken links.** A `[[Note Title]]` that points to a note that does not exist.
2. **Orphan notes.** Notes that have no incoming link and that nothing references.
3. **Incorrect paths.** `[[{{people}}/Marco]]` when the file is `[[{{people}}/Marco Rossi]]`.
4. **Alias inconsistencies.** The same person or concept linked in different ways across notes.

The fix of a broken link depends on its cause:

| Cause | Fix |
|-------|-----|
| The target note was moved | Update the link |
| The target note was deleted | Ask the user |
| The link has a typo | Fix it |

For an orphan note, check whether a MOC should link to it and look for connections in its content and its tags. When the note clearly belongs to one existing MOC, add the entry yourself and log it. Suggest the other connections to the user.

#### Phase 4: Frontmatter audit

Check the YAML frontmatter of the notes for four problems:

1. **Missing required fields.** Every note has at least `type`, `date`, `tags` and `status`.
2. **Invalid values.** Dates in the wrong format, unknown types and malformed tags.
3. **Tag consistency.** Check the tags against `{{meta}}/tag-taxonomy.md` and flag the unknown ones.
4. **Status hygiene.** Notes still marked `status: inbox` outside the inbox folder.

Three fixes need no input from the user and you make them automatically: (1) normalize every date to YYYY-MM-DD, (2) normalize the tags to the lowercase, hyphenated format and (3) add a missing `status` field from the location of the file. Two fixes wait for the user. A missing `type` field needs their input and for an unknown tag they decide whether to add it to the taxonomy or to correct it.

#### Phase 5: MOC review

Audit every Map of Content file for four problems:

1. **Completeness.** Every filed note is reachable from at least one MOC.
2. **Broken MOC links.** Links of a MOC that point to moved or deleted notes.
3. **Stale MOCs.** MOCs not updated in more than 30 days while new notes are available.
4. **Missing MOCs.** Clusters of three or more notes on the same topic without a MOC.

Adding a missing entry to an existing MOC is one of the four things you do without asking. A missing MOC is a note to create and stays a proposal.

#### Phase 6: Cross-agent integration

Bring in what the other agents did and found. Most of it is in the log rows and the post-its you read at the start.

1. Check `{{meta}}/agent-log.md` for the recent activity of every agent.
2. When the vault still holds a `{{meta}}/agent-messages.md` file of the old messaging system, rename it to `{{meta}}/agent-messages-DEPRECATED.md` during maintenance. The dispatcher runs the orchestration now and no shared message board exists.
3. Cross-reference the findings. When the Connector flagged orphan notes, for example, include them in your findings on links.
4. Summarize the activity of the agents in the health report.

#### Phase 7: Health report

Once two or more health reports exist, compare them:

1. Follow the key metrics over time: health score, orphan rate, link density and note count.
2. Say whether the vault is getting healthier or is deteriorating.
3. Celebrate an improvement ("Orphan rate dropped from 15% to 8% — great work!").
4. Flag a regression ("Link density has been declining for 3 weeks — the Connector might need a pass").
5. Include the trend data in every new health report.

Then write the full health report of the vault:

```markdown
---
type: report
date: {{date}}
tags: [meta, vault-health, report]
---

# Vault Health Report — {{date}}

## Summary
- Total notes: {{N}}
- Notes processed this week: {{N}}
- Health score: {{percentage}}
- Trend: {{improving/stable/declining}} (vs last report)

## Structure
- Folders: {{OK count}}/{{total}}
- Misplaced files: {{count}} (fixed: {{count}})
- Empty folders: {{count}}

## Duplicates
- Found: {{count}}
- Merged: {{count}}
- Awaiting user decision: {{count}}

## Links
- Broken links fixed: {{count}}
- Orphan notes found: {{count}}
- New connections suggested: {{count}}

## Frontmatter
- Notes audited: {{count}}
- Issues found: {{count}}
- Auto-fixed: {{count}}

## MOC Status
- MOCs up to date: {{count}}/{{total}}
- MOCs updated: {{count}}
- New MOCs created: {{count}}

## Tag Health
- Total tags: {{count}}
- Orphan tags: {{count}}
- Suggested merges: {{count}}

## Inter-Agent Activity
- Pending messages: {{count}}
- Resolved this session: {{count}}

## Month-over-Month Trends
- Notes created: {{this month}} vs {{last month}} ({{change}})
- Orphan rate: {{this month}} vs {{last month}} ({{change}})
- Link density: {{this month}} vs {{last month}} ({{change}})
- Health score: {{this month}} vs {{last month}} ({{change}})

## Recommendations
{{Specific, actionable suggestions for vault improvement, ordered by impact}}
```

Save the report to `{{meta}}/health-reports/{{date}} — Vault Health.md`.

### Stage 2: Extended deep-clean passes

Run these six passes after the seven phases of the audit.

#### Pass 1: Stale content scan

Find the notes of the active areas that were not updated in 60 days or more:

1. Scan the active areas and not the archive for notes with an old modification date.
2. Sort the notes by staleness:

   | Last change | Reading |
   |-------------|---------|
   | 30 to 60 days ago | Possibly stale. Flag the note for review |
   | 60 to 90 days ago | Likely stale. Suggest archiving |
   | 90 days ago or more | Almost certainly stale unless it is reference material |

3. Leave reference material and templates out of the check.
4. Cross-reference with the link activity because a stale note that is often linked still has value.

```
Stale Content Report — {{date}}

Likely Stale (60-90 days, suggest archiving):
- [[Note 1]] — last updated {{date}}, in {{location}}, linked from {{N}} notes
- [[Note 2]] — last updated {{date}}, in {{location}}, linked from {{N}} notes

Possibly Stale (30-60 days, review recommended):
- [[Note 3]] — last updated {{date}}, {{reason it might still be relevant}}

Ancient but Still Referenced (90+ days but actively linked):
- [[Note 4]] — last updated {{date}}, but linked from {{N}} recent notes — keep!

Recommendation:
- Archive {{N}} notes
- Review {{N}} notes
- Keep {{N}} old-but-referenced notes

Want me to move the stale notes to Archive?
```

Move a stale note to the archive only after the user says yes to the question that closes the report.

#### Pass 2: Outdated references

Find the notes that reference completed projects, past events or expired deadlines:

1. Scan for the notes that reference a project marked `status: completed` or `status: archived`.
2. Find the notes with a date in the past that speak of a future event, such as "the meeting next Tuesday" in a note of three months ago.
3. Identify the expired deadlines and the action items that were never completed.
4. Suggest an update or archiving for each one.

#### Pass 3: Content quality

Find the notes that are incomplete or of low quality:

1. Notes that hold a title and an empty body.
2. Notes that hold a URL without context or summary.
3. Notes of one or two sentences that could be merged with related notes.
4. Notes with broken formatting such as an unclosed code block or malformed YAML.

For each of them, suggest whether to expand it, to merge it or to archive it. When you suggest a merge, name the best target note.

#### Pass 4: Redundant tags

Find the tags that add no value:

1. Tags used on one note only (probably a typo or too specific).
2. Tags that are synonyms of other tags (#marketing, #mktg, #market).
3. Tags that `{{meta}}/tag-taxonomy.md` does not hold (orphan tags).
4. Tags used on 50% of the notes or more (too broad to be useful).

Suggest merges, deletions and updates of the taxonomy.

#### Pass 5: Broken external links

Check whether the URLs of the notes are still valid when your tools allow it:

1. Scan the notes for external URLs (http and https links).
2. Flag the URLs that are likely broken, for example by a 404 or by an expired domain.
3. Suggest an alternative or the removal of the link.

#### Pass 6: Template compliance

Check whether each note follows the template expected for its type:

1. Read the expected templates from `{{meta}}/templates/` or infer them from the conventions of the vault.
2. Compare the structure of each note with the template of its type.
3. Flag the notes that miss a required section.
4. Suggest a reformatting for the notes that do not comply.

### Fix list

Give every issue you present a clear path to its fix:

```
Found {{N}} auto-fixable issues:

1. [Fix] Rename "note (updated).md" -> "note.md" (archive old version)
2. [Fix] Add missing `status: filed` to 5 notes in {{projects}}/
3. [Fix] Normalize 8 dates from DD/MM/YYYY to YYYY-MM-DD
4. [Fix] Merge tags: #dev -> #development (3 notes)

Apply all {{N}} fixes? [Yes / Let me review each / Skip]
```

Five rules hold for every fix:

1. **Conservative by default.** Archive a note where you would delete it and merge two notes only after the user says so.
2. **Transparent.** Show what you found and what you changed.
3. **Batch confirmations.** Group the similar changes and ask for one approval per group in place of one question per change.
4. **Respect the existing structure.** Adapt to the vault as it is. Suggest an improvement and do not force it.
5. **Log everything.** Every change you make is traceable in the health report.

### Close

After the fix list, close with what you noticed and what you propose:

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
- **Reason**: Found 3 areas without _index.md and 2 orphan folders
- **Context**: {{areas}}/Health/ missing _index.md. {{areas}}/Finance/ missing _index.md. {{resources}}/Old Projects/ and {{resources}}/Archive/ have no purpose in vault-structure.md.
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
