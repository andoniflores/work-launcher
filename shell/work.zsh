# Project launcher (`work <name>` cds into the project and opens VS Code with the configured harness)
work() {
  case "${1:-}" in
    ""|add|mv|rename|rm|remove|del|ls|list|path|harness|config|help|-h|--help)
      bash "$HOME/.local/bin/work" "$@"
      ;;
    *)
      local target
      target=$(bash "$HOME/.local/bin/work" --resolve "$@") || return $?
      cd "$target" || return $?
      ;;
  esac
}

_work() {
  local projects_file="${XDG_CONFIG_HOME:-$HOME/.config}/work/projects"
  local -a subcmds projects harness_subcmds harness_presets open_opts
  subcmds=(
    'add:Save a project mapping'
    'mv:Rename a project mapping'
    'rename:Rename a project mapping'
    'rm:Remove a project mapping'
    'ls:List saved projects'
    'list:List saved projects'
    'path:Print project path'
    'harness:Configure default or per-project AI harness'
    'help:Show usage'
  )
  harness_subcmds=(
    'select:Interactively pick default or per-project harness'
    'default:Show or set global default harness'
    'set:Set harness override for a project'
    'unset:Remove a project harness override'
    'help:Show harness usage'
  )
  harness_presets=(
    'agy:Antigravity CLI'
    'gemini:Gemini CLI'
    'claude:Claude Code CLI'
    'codex:Codex CLI'
    'none:Disable auto-start task'
  )
  open_opts=(
    '--harness:Override harness for this launch'
    '--no-harness:Skip modifying .vscode/tasks.json for this launch'
  )

  if [[ -f "$projects_file" ]]; then
    local line
    while IFS= read -r line; do
      [[ -z "$line" || "$line" == \#* || "$line" != *=* ]] && continue
      projects+=("${line%%=*}")
    done < "$projects_file"
  fi

  local prev="${words[CURRENT-1]:-}"
  if [[ "$prev" == "--harness" || "$prev" == "-H" ]]; then
    _describe 'harness' harness_presets
    return
  fi

  if (( CURRENT == 2 )); then
    _describe 'project' projects
    _describe 'command' subcmds
    return
  fi

  case "${words[2]}" in
    mv|rename)
      if (( CURRENT == 3 )); then
        _describe 'project' projects
      elif (( CURRENT == 4 )) && [[ "${words[3]}" == "-f" || "${words[3]}" == "--force" ]]; then
        _describe 'project' projects
      fi
      ;;
    rm|remove|del|path)
      if (( CURRENT == 3 )); then
        _describe 'project' projects
      fi
      ;;
    add)
      if (( CURRENT == 4 )); then
        _files -/
        _values 'option' '--harness[Set per-project harness]'
      elif (( CURRENT > 4 )); then
        _values 'option' '--harness[Set per-project harness]'
      fi
      ;;
    harness|config)
      if (( CURRENT == 3 )); then
        _describe 'harness command' harness_subcmds
      elif (( CURRENT == 4 )); then
        case "${words[3]}" in
          select|choose|pick|set|unset|clear|rm)
            _describe 'project' projects
            ;;
          default)
            _describe 'harness' harness_presets
            ;;
        esac
      elif (( CURRENT == 5 )) && [[ "${words[3]}" == "set" ]]; then
        local -a project_presets
        project_presets=('default:Inherit global default' "${harness_presets[@]}")
        _describe 'harness' project_presets
      fi
      ;;
    *)
      _describe 'option' open_opts
      ;;
  esac
}

if (( $+functions[compdef] )); then
  compdef _work work
fi
