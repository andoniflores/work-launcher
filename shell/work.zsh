# Project launcher (`work <name>` cds into the project and opens VS Code with auto-agy)
work() {
  case "${1:-}" in
    ""|add|rm|remove|del|ls|list|path|help|-h|--help)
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
  local -a subcmds projects
  subcmds=(
    'add:Save a project mapping'
    'rm:Remove a project mapping'
    'ls:List saved projects'
    'list:List saved projects'
    'path:Print project path'
    'help:Show usage'
  )
  if [[ -f "$projects_file" ]]; then
    local line
    while IFS= read -r line; do
      [[ -z "$line" || "$line" == \#* || "$line" != *=* ]] && continue
      projects+=("${line%%=*}")
    done < "$projects_file"
  fi

  if (( CURRENT == 2 )); then
    _describe 'project' projects
    _describe 'command' subcmds
  elif (( CURRENT == 3 )); then
    case "${words[2]}" in
      rm|remove|del|path)
        _describe 'project' projects
        ;;
    esac
  elif (( CURRENT == 4 )) && [[ "${words[2]}" == "add" ]]; then
    _files -/
  fi
}

if (( $+functions[compdef] )); then
  compdef _work work
fi
