#!/usr/bin/env bash
# Tests for adapters/antigravity-cli/adapter.sh
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
source "$ROOT/adapters/lib.sh"
source "$ROOT/adapters/antigravity-cli/adapter.sh"

test_agy_translate_dispatcher_writes_plugin_rules_agents_md() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  cat > "$src/DISPATCHER.md" <<'EOF'
# Dispatcher
Read `.platform/references/agents.md` and `DISPATCHER.md`.
EOF
  adapter_translate_dispatcher "$src/DISPATCHER.md" "$dst"
  local out="$dst/.agents/plugins/mbif-crew/rules/AGENTS.md"
  local result=0
  [[ -f "$out" ]] || { echo "rules/AGENTS.md missing"; result=1; }
  grep -q '\.agents/plugins/mbif-crew/references/agents\.md' "$out" || { echo "platform path not rewritten"; cat "$out"; result=1; }
  grep -q 'AGENTS\.md' "$out" || { echo "DISPATCHER.md not rewritten"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_references_copies_md_files() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/references"
  echo "See .platform/agents/scribe.md" > "$src/references/agents.md"
  adapter_translate_references "$src/references" "$dst"
  local out="$dst/.agents/plugins/mbif-crew/references/agents.md"
  local result=0
  [[ -f "$out" ]] || { echo "reference missing"; result=1; }
  grep -q '\.agents/plugins/mbif-crew/agents/scribe\.md' "$out" || { echo "path not rewritten"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_skills_copies_skill_md_and_honors_exclude() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/skills/keep-me" "$src/skills/skip-me"
  cat > "$src/skills/keep-me/SKILL.md" <<'EOF'
---
name: keep-me
description: Included skill
---
Use .platform/references/agents.md
EOF
  cat > "$src/skills/skip-me/SKILL.md" <<'EOF'
---
name: skip-me
description: Excluded skill
exclude: [antigravity-cli]
---
Body
EOF
  adapter_translate_skills "$src/skills" "$dst"
  local result=0
  [[ -f "$dst/.agents/plugins/mbif-crew/skills/keep-me/SKILL.md" ]] || { echo "keep-me missing"; result=1; }
  [[ ! -d "$dst/.agents/plugins/mbif-crew/skills/skip-me" ]] || { echo "skip-me should be excluded"; result=1; }
  grep -q '\.agents/plugins/mbif-crew/references/agents\.md' "$dst/.agents/plugins/mbif-crew/skills/keep-me/SKILL.md" \
    || { echo "skill path not rewritten"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_agents_maps_models_and_subagent_flags() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/agents"
  cat > "$src/agents/architect.md" <<'EOF'
---
name: architect
description: Vault architect
model: high
capabilities: [read, write, edit, bash]
---
Body for architect.
EOF
  cat > "$src/agents/scribe.md" <<'EOF'
---
name: scribe
description: Capture notes
model: mid
capabilities: [read, write]
---
Body for scribe.
EOF
  cat > "$src/agents/sorter.md" <<'EOF'
---
name: sorter
description: Inbox triage
model: low
capabilities: [read, write]
---
Body for sorter.
EOF
  adapter_translate_agents "$src/agents" "$dst"
  local result=0
  local base="$dst/.agents/plugins/mbif-crew/agents"
  grep -q '^subagent: true$' "$base/architect.md" || { echo "subagent: true missing"; result=1; }
  grep -q '^mainAgent: false$' "$base/architect.md" || { echo "mainAgent: false missing"; result=1; }
  grep -q '^model: pro$' "$base/architect.md" || { echo "high should map to pro"; cat "$base/architect.md"; result=1; }
  grep -q '^model: flash$' "$base/scribe.md" || { echo "mid should map to flash"; result=1; }
  grep -q '^model: flash_lite$' "$base/sorter.md" || { echo "low should map to flash_lite"; result=1; }
  grep -q '^Body for architect\.' "$base/architect.md" || { echo "body missing"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_agents_supports_crlf_frontmatter() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/agents"
  printf '%s\r\n' \
    '---' \
    'name: scribe' \
    'description: >' \
    '  Capture notes' \
    '  across CRLF' \
    'model: mid' \
    'capabilities: [read, write]' \
    '---' \
    '' \
    'Body text.' > "$src/agents/scribe.md"
  adapter_translate_agents "$src/agents" "$dst"
  local out="$dst/.agents/plugins/mbif-crew/agents/scribe.md"
  local result=0
  grep -q '^name: scribe$' "$out" || { echo "name missing"; result=1; }
  grep -q '^model: flash$' "$out" || { echo "model wrong"; result=1; }
  grep -q '^Body text\.' "$out" || { echo "body missing"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_hooks_creates_hooks_json_and_wrapper() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/hooks"
  cat > "$src/hooks/protect.hook.yaml" <<'EOF'
name: protect
script: protect.sh
triggers:
  - event: before-tool-use
    match-tool: [edit, write]
EOF
  cat > "$src/hooks/protect.sh" <<'EOF'
#!/usr/bin/env bash
jq -r '"\(.event)|\(.tool)|\(.session_id)|\(.cwd)"'
EOF
  cat > "$src/hooks/notify.hook.yaml" <<'EOF'
name: notify
script: notify.sh
triggers:
  - event: on-notification
EOF
  cat > "$src/hooks/notify.sh" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF

  adapter_translate_hooks "$src/hooks" "$dst"
  local plugin="$dst/.agents/plugins/mbif-crew"
  local result=0
  [[ -f "$plugin/hooks.json" ]] || { echo "hooks.json missing"; result=1; }
  [[ -f "$plugin/hooks/protect-wrapper.sh" ]] || { echo "wrapper missing"; result=1; }
  [[ ! -f "$plugin/hooks/notify-wrapper.sh" ]] || { echo "unsupported on-notification should be skipped"; result=1; }
  jq -e '."mbif-crew".PreToolUse[0].matcher == "edit_file|write_file"' "$plugin/hooks.json" >/dev/null \
    || { echo "matcher wrong"; cat "$plugin/hooks.json"; result=1; }
  jq -e '."mbif-crew".PreToolUse[0].hooks[0].command == "bash ./hooks/protect-wrapper.sh"' "$plugin/hooks.json" >/dev/null \
    || { echo "hook command wrong"; cat "$plugin/hooks.json"; result=1; }

  # Verify camelCase Antigravity payload translates cleanly to neutral schema
  local out
  out="$(cd "$plugin" && bash ./hooks/protect-wrapper.sh <<< '{"conversationId":"c1","workspacePaths":["/vault"],"toolCall":{"name":"write_file","args":{"Path":"/vault/a.md"}}}')"
  [[ "$out" == "before-tool-use|write_file|c1|/vault" ]] \
    || { echo "wrapper translation wrong (got: $out)"; result=1; }

  rm -rf "$src" "$dst"
  return $result
}

test_agy_translate_mcp_local_and_remote() {
  local src; src="$(mktemp -d)"
  local dst; dst="$(mktemp -d)"
  mkdir -p "$src/mcp"
  cat > "$src/mcp/servers.yaml" <<'EOF'
servers:
  - name: local-srv
    type: local
    command: [npx, -y, "@example/mcp"]
  - name: gmail
    type: http
    url: https://gmail.mcp.claude.com/mcp
EOF
  adapter_translate_mcp "$src/mcp" "$dst"
  local out="$dst/.agents/plugins/mbif-crew/mcp_config.json"
  local result=0
  [[ -f "$out" ]] || { echo "mcp_config.json missing"; result=1; }
  jq -e '.mcpServers["local-srv"].command == "npx"' "$out" >/dev/null || { echo "local command wrong"; result=1; }
  jq -e '.mcpServers.gmail.url == "https://gmail.mcp.claude.com/mcp"' "$out" >/dev/null || { echo "remote url wrong"; result=1; }
  rm -rf "$src" "$dst"
  return $result
}

test_agy_adapter_build_end_to_end() {
  local dst; dst="$(mktemp -d)"
  adapter_build "$ROOT" "$dst"
  local plugin="$dst/.agents/plugins/mbif-crew"
  local result=0
  [[ -f "$plugin/plugin.json" ]] || { echo "plugin.json missing"; result=1; }
  [[ -f "$plugin/rules/AGENTS.md" ]] || { echo "rules/AGENTS.md missing"; result=1; }
  [[ -f "$plugin/agents/architect.md" ]] || { echo "architect.md missing"; result=1; }
  [[ -f "$plugin/skills/onboarding/SKILL.md" ]] || { echo "onboarding SKILL.md missing"; result=1; }
  [[ -f "$plugin/hooks.json" ]] || { echo "hooks.json missing"; result=1; }
  [[ -f "$plugin/mcp_config.json" ]] || { echo "mcp_config.json missing"; result=1; }
  jq -e '.name == "mbif-crew"' "$plugin/plugin.json" >/dev/null || { echo "plugin.json name wrong"; result=1; }
  rm -rf "$dst"
  return $result
}
