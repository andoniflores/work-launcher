#!/usr/bin/env bash
# Installer for work-launcher. Supports copy (default), --link, --harness, --no-prompt, and --uninstall.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/work"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"

START_MARKER="# >>> work-launcher >>>"
END_MARKER="# <<< work-launcher <<<"

usage() {
  cat <<'EOF'
Usage:
  ./install.sh [options]
    --link               Symlink files from this repo instead of copying
    --harness <cmd>      Set default AI harness non-interactively (e.g. agy, gemini, claude, codex, none)
    --no-prompt, -y      Skip interactive default harness prompt
    --uninstall          Remove installed files and ~/.zshrc hook (keeps saved config & projects)
    -h, --help           Show this help
EOF
}

remove_zshrc_block() {
  [[ -f "$ZSHRC" ]] || return 0
  grep -Fq "$START_MARKER" "$ZSHRC" || return 0

  local tmp
  tmp="$(mktemp)"
  awk -v start="$START_MARKER" -v end="$END_MARKER" '
    $0 == start { skip = 1; next }
    $0 == end { skip = 0; next }
    !skip { print }
  ' "$ZSHRC" > "$tmp"
  mv "$tmp" "$ZSHRC"
}

install_files() {
  local mode="$1"
  local has_harness_arg="$2"
  local harness_arg="$3"
  local no_prompt="$4"

  mkdir -p "$BIN_DIR" "$CONFIG_DIR"

  if [[ "$mode" == "link" ]]; then
    ln -sfn "$REPO_DIR/bin/work" "$BIN_DIR/work"
    ln -sfn "$REPO_DIR/shell/work.zsh" "$CONFIG_DIR/work.zsh"
  else
    rm -f "$BIN_DIR/work" "$CONFIG_DIR/work.zsh"
    cp "$REPO_DIR/bin/work" "$BIN_DIR/work"
    cp "$REPO_DIR/shell/work.zsh" "$CONFIG_DIR/work.zsh"
  fi
  chmod +x "$BIN_DIR/work"

  touch "$ZSHRC"
  remove_zshrc_block
  cat >> "$ZSHRC" <<EOF

$START_MARKER
case ":\$PATH:" in
  *":\$HOME/.local/bin:"*) ;;
  *) export PATH="\$HOME/.local/bin:\$PATH" ;;
esac
_work_zsh="\${XDG_CONFIG_HOME:-\$HOME/.config}/work/work.zsh"
[ -f "\$_work_zsh" ] && source "\$_work_zsh"
unset _work_zsh
$END_MARKER
EOF

  echo "Installed:"
  echo "  $BIN_DIR/work"
  echo "  $CONFIG_DIR/work.zsh"
  echo "  hook added to $ZSHRC"

  if [[ "$has_harness_arg" -eq 1 ]]; then
    echo
    bash "$BIN_DIR/work" harness default "$harness_arg"
  elif [[ "$no_prompt" -eq 0 && -t 0 ]]; then
    echo
    bash "$BIN_DIR/work" harness select || true
  else
    local current_default
    current_default="$(bash "$BIN_DIR/work" harness default)"
    echo "  default harness: $current_default (change anytime with 'work harness select')"
  fi

  echo
  echo "Reload your shell with: exec zsh"
}

uninstall_files() {
  rm -f "$BIN_DIR/work" "$CONFIG_DIR/work.zsh"
  remove_zshrc_block
  echo "Uninstalled work-launcher (kept saved config and project mappings in $CONFIG_DIR if present)."
}

main() {
  local mode="copy"
  local action="install"
  local has_harness_arg=0
  local harness_arg=""
  local no_prompt=0

  while [[ "$#" -gt 0 ]]; do
    case "$1" in
      --link)
        mode="link"
        shift
        ;;
      --harness|-H)
        if [[ "$#" -lt 2 ]]; then
          echo "install.sh: missing value for $1" >&2
          exit 1
        fi
        has_harness_arg=1
        harness_arg="$2"
        shift 2
        ;;
      --harness=*)
        has_harness_arg=1
        harness_arg="${1#*=}"
        shift
        ;;
      --no-prompt|-y|--non-interactive)
        no_prompt=1
        shift
        ;;
      --uninstall)
        action="uninstall"
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        echo "Unknown option: $1" >&2
        usage >&2
        exit 1
        ;;
    esac
  done

  if [[ "$action" == "uninstall" ]]; then
    uninstall_files
  else
    install_files "$mode" "$has_harness_arg" "$harness_arg" "$no_prompt"
  fi
}

main "$@"
