#!/usr/bin/env bash
# =============================================================================
# adapters/antigravity-cli/adapter.sh — Antigravity CLI framework adapter
# =============================================================================
# Sourced by scripts/build.sh AFTER adapters/lib.sh.
# Translates source files into a dist/antigravity-cli/ workspace plugin tree
# at .agents/plugins/mbif-crew/ that Antigravity CLI discovers automatically.
# =============================================================================

AGY_PLATFORM="antigravity-cli"
AGY_FW_DIR="agents/plugins/mbif-crew"
AGY_DISPATCHER="AGENTS.md"

# Event vocabulary → Antigravity CLI native hook event name.
# Antigravity does not expose a Notification hook event; unsupported events
# return empty and are skipped.
agy_event_to_native() {
  local event="$1"
  case "$event" in
    before-tool-use)  echo "PreToolUse" ;;
    after-tool-use)   echo "PostToolUse" ;;
    on-session-start) echo "SessionStart" ;;
    on-prompt-submit) echo "PreInvocation" ;;
    *)                echo "" ;;
  esac
}

# Neutral model tier → Antigravity subagent model alias.
agy_model_to_native() {
  local model="$1"
  case "$model" in
    */*)   echo "$model" ;;
    low)   echo "flash_lite" ;;
    mid)   echo "flash" ;;
    high)  echo "pro" ;;
    "")    echo "inherit" ;;
    *)     echo "$model" ;;
  esac
}

# Match-tool token → Antigravity tool name for PreToolUse / PostToolUse matchers.
agy_match_tool_to_native() {
  local token="$1"
  case "$token" in
    read)   echo "read_file" ;;
    write)  echo "write_file" ;;
    edit)   echo "edit_file" ;;
    bash)   echo "run_command" ;;
    *)      echo "$token" ;;
  esac
}

# adapter_translate_dispatcher <source_dispatcher_md> <dest_root>
# Places DISPATCHER.md at .agents/plugins/mbif-crew/rules/AGENTS.md so
# Antigravity loads it automatically whenever the plugin is active.
adapter_translate_dispatcher() {
  local src="$1" dst="$2"
  [[ -f "$src" ]] || return 0
  local out_dir="$dst/.$AGY_FW_DIR/rules"
  mkdir -p "$out_dir"
  cp "$src" "$out_dir/$AGY_DISPATCHER"
  rewrite_platform_paths "$out_dir/$AGY_DISPATCHER" "$AGY_FW_DIR" "$AGY_DISPATCHER"
}

# adapter_translate_references <source_refs_dir> <dest_root>
adapter_translate_references() {
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  local out="$dst/.$AGY_FW_DIR/references"
  mkdir -p "$out"
  for f in "$src"/*.md; do
    [[ -f "$f" ]] || continue
    should_include "$f" "$AGY_PLATFORM" || continue
    cp "$f" "$out/"
    rewrite_platform_paths "$out/$(basename "$f")" "$AGY_FW_DIR" "$AGY_DISPATCHER"
  done
}

# adapter_translate_skills <source_skills_dir> <dest_root>
adapter_translate_skills() {
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  for skill_dir in "$src"/*/; do
    [[ -f "${skill_dir}SKILL.md" ]] || continue
    should_include "${skill_dir}SKILL.md" "$AGY_PLATFORM" || continue
    local name; name="$(basename "$skill_dir")"
    local out="$dst/.$AGY_FW_DIR/skills/$name"
    mkdir -p "$out"
    cp "${skill_dir}SKILL.md" "$out/SKILL.md"
    rewrite_platform_paths "$out/SKILL.md" "$AGY_FW_DIR" "$AGY_DISPATCHER"
  done
}

# adapter_translate_agents <source_agents_dir> <dest_root>
# Generates Antigravity subagent files with subagent: true and model tier aliases.
adapter_translate_agents() {
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0
  local out_dir="$dst/.$AGY_FW_DIR/agents"
  mkdir -p "$out_dir"

  while IFS= read -r agent; do
    [[ -f "$agent" ]] || continue
    should_include "$agent" "$AGY_PLATFORM" || continue

    local name; name="$(parse_frontmatter "$agent" name)"
    local model_raw; model_raw="$(parse_frontmatter "$agent" model)"
    local model_out; model_out="$(agy_model_to_native "$model_raw")"

    local out_file="$out_dir/$(basename "$agent")"
    {
      echo "---"
      echo "name: $name"
      # Copy description block verbatim (may be folded YAML with continuation lines)
      awk '{ sub(/\r$/, "") } /^---$/{n++; next} n==1 && /^description:/{print; in_desc=1; next} n==1 && in_desc && /^[[:space:]]/{print; next} n==1 && in_desc && !/^[[:space:]]/{in_desc=0} n>=2{exit}' "$agent"
      echo "subagent: true"
      echo "mainAgent: false"
      echo "model: $model_out"
      echo "---"
      agent_body "$agent"
    } > "$out_file"
    rewrite_platform_paths "$out_file" "$AGY_FW_DIR" "$AGY_DISPATCHER"
  done < <(enumerate_agents "$src")
}

# adapter_translate_hooks <source_hooks_dir> <dest_root>
# Writes Antigravity native hooks.json at the plugin root plus wrapper scripts.
# Antigravity executes hook commands with cwd set to the plugin directory, so
# relative ./hooks/<name>-wrapper.sh paths resolve regardless of tool cwd.
adapter_translate_hooks() {
  local src="$1" dst="$2"
  [[ -d "$src" ]] || return 0

  local plugin_root="$dst/.$AGY_FW_DIR"
  local hooks_out="$plugin_root/hooks"
  mkdir -p "$hooks_out"

  local tpl_dir; tpl_dir="$(dirname "${BASH_SOURCE[0]}")/templates"
  local hooks_json='{"mbif-crew":{}}'
  local have_any=0

  while IFS= read -r yaml; do
    [[ -f "$yaml" ]] || continue
    should_include "$yaml" "$AGY_PLATFORM" || continue

    local meta; meta="$(parse_hook_yaml "$yaml")"
    local hook_name; hook_name="$(echo "$meta" | grep '^name=' | head -1 | cut -d= -f2-)"
    local script; script="$(echo "$meta" | grep '^script=' | head -1 | cut -d= -f2-)"
    local event; event="$(echo "$meta" | grep '^event=' | head -1 | cut -d= -f2-)"
    local match_tool; match_tool="$(echo "$meta" | grep '^match-tool=' | head -1 | cut -d= -f2- || true)"

    [[ -f "$src/$script" ]] || continue

    local agy_event; agy_event="$(agy_event_to_native "$event")"
    [[ -n "$agy_event" ]] || continue

    # Copy the hook script
    cp "$src/$script" "$hooks_out/$script"
    chmod +x "$hooks_out/$script"
    rewrite_platform_paths "$hooks_out/$script" "$AGY_FW_DIR" "$AGY_DISPATCHER"

    # Generate wrapper script from template
    local wrapper_name="${hook_name}-wrapper.sh"
    sed -e "s/__HOOK_NAME__/$hook_name/g" -e "s/__EVENT_NAME__/$event/g" \
      "$tpl_dir/agy-hook-wrapper.sh.tmpl" > "$hooks_out/$wrapper_name"
    chmod +x "$hooks_out/$wrapper_name"

    local hook_cmd="bash ./hooks/$wrapper_name"

    # Tool events (PreToolUse, PostToolUse) use grouped matcher+hooks entries;
    # lifecycle events (SessionStart, PreInvocation) use flat handler arrays.
    if [[ "$agy_event" == "PreToolUse" || "$agy_event" == "PostToolUse" ]]; then
      local matcher="*"
      if [[ -n "$match_tool" ]]; then
        matcher=""
        for t in $match_tool; do
          local native; native="$(agy_match_tool_to_native "$t")"
          if [[ -z "$matcher" ]]; then
            matcher="$native"
          else
            matcher="$matcher|$native"
          fi
        done
      fi
      hooks_json="$(echo "$hooks_json" | jq \
        --arg ev "$agy_event" \
        --arg matcher "$matcher" \
        --arg cmd "$hook_cmd" \
        '."mbif-crew"[$ev] += [{ matcher: $matcher, hooks: [{ type: "command", command: $cmd, timeout: 10 }] }]')"
    else
      hooks_json="$(echo "$hooks_json" | jq \
        --arg ev "$agy_event" \
        --arg cmd "$hook_cmd" \
        '."mbif-crew"[$ev] += [{ type: "command", command: $cmd, timeout: 10 }]')"
    fi
    have_any=1
  done < <(enumerate_hooks "$src")

  if [[ $have_any -eq 0 ]]; then
    rmdir "$hooks_out" 2>/dev/null || true
    return 0
  fi

  echo "$hooks_json" | jq '.' > "$plugin_root/hooks.json"
}

# adapter_translate_mcp <source_mcp_dir> <dest_root>
# Translates mcp/servers.yaml into .agents/plugins/mbif-crew/mcp_config.json.
adapter_translate_mcp() {
  local src="$1" dst="$2"
  local yaml="$src/servers.yaml"
  [[ -f "$yaml" ]] || return 0

  local plugin_root="$dst/.$AGY_FW_DIR"
  mkdir -p "$plugin_root"

  local json='{}'
  local current_name="" current_cmd="" current_url="" current_type=""

  _agy_flush_mcp() {
    [[ -z "$current_name" ]] && return 0
    if [[ "$current_type" == "local" || -n "$current_cmd" ]]; then
      local cmd_first; cmd_first="$(echo "$current_cmd" | awk '{print $1}')"
      local cmd_rest; cmd_rest="$(echo "$current_cmd" | awk '{$1=""; print}' | sed 's/^ *//')"
      local args_json; args_json="$(echo "$cmd_rest" | jq -R 'split(" ") | map(select(length > 0))')"
      json="$(echo "$json" | jq --arg n "$current_name" --arg c "$cmd_first" --argjson a "$args_json" \
        '.mcpServers[$n] = {command: $c, args: $a}')"
    else
      json="$(echo "$json" | jq --arg n "$current_name" --arg u "$current_url" \
        '.mcpServers[$n] = {url: $u}')"
    fi
  }

  while IFS= read -r line; do
    case "$line" in
      *"- name:"*)
        _agy_flush_mcp
        current_name="$(echo "$line" | sed 's/.*- name:[[:space:]]*//' | tr -d '"')"
        current_cmd=""
        current_url=""
        current_type="local"
        ;;
      *"type:"*)
        current_type="$(echo "$line" | sed 's/.*type:[[:space:]]*//' | tr -d '"')"
        ;;
      *"command:"*"["*)
        current_cmd="$(echo "$line" | sed 's/.*command:[[:space:]]*\[//' | sed 's/\][[:space:]]*$//' | tr -d '"' | sed 's/,[[:space:]]*/ /g')"
        ;;
      *"url:"*)
        current_url="$(echo "$line" | sed 's/.*url:[[:space:]]*//' | tr -d '"')"
        ;;
    esac
  done < "$yaml"
  _agy_flush_mcp

  echo "$json" | jq '.' > "$plugin_root/mcp_config.json"
}

# adapter_finalize <source_root> <dest_root>
# Writes the plugin manifest plugin.json so Antigravity discovers the workspace plugin.
adapter_finalize() {
  local src="$1" dst="$2"
  local plugin_root="$dst/.$AGY_FW_DIR"
  mkdir -p "$plugin_root"

  jq -n '{
    name: "mbif-crew",
    displayName: "My Brain Is Full — Crew",
    description: "Multi-agent Obsidian vault management crew (agents, skills, hooks, and MCP servers).",
    version: "1.0.0",
    author: { name: "Christian Di Maio", url: "https://github.com/gnekt/My-Brain-Is-Full-Crew" },
    repository: "https://github.com/gnekt/My-Brain-Is-Full-Crew"
  }' > "$plugin_root/plugin.json"
}

# adapter_build <source_root> <dest_root>
adapter_build() {
  local src="$1" dst="$2"
  rm -rf "$dst"
  mkdir -p "$dst"
  adapter_translate_dispatcher "$src/DISPATCHER.md" "$dst"
  adapter_translate_references "$src/references" "$dst"
  adapter_translate_skills "$src/skills" "$dst"
  adapter_translate_agents "$src/agents" "$dst"
  adapter_translate_hooks "$src/hooks" "$dst"
  adapter_translate_mcp "$src/mcp" "$dst"
  adapter_finalize "$src" "$dst"
}
