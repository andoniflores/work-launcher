#!/usr/bin/env bash
# Installer for work-launcher. Supports copy (default), --link, and --uninstall.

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
  ./install.sh             Install bin/work and shell/work.zsh and wire ~/.zshrc
  ./install.sh --link      Symlink files from this repo instead of copying
  ./install.sh --uninstall Remove installed files and ~/.zshrc hook (keeps projects list)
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
  mkdir -p "$BIN_DIR" "$CONFIG_DIR"

  if [[ "$mode" == "link" ]]; then
    ln -sfn "$REPO_DIR/bin/work" "$BIN_DIR/work"
    ln -sfn "$REPO_DIR/shell/work.zsh" "$CONFIG_DIR/work.zsh"
  else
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
  echo
  echo "Reload your shell with: exec zsh"
}

uninstall_files() {
  rm -f "$BIN_DIR/work" "$CONFIG_DIR/work.zsh"
  remove_zshrc_block
  echo "Uninstalled work-launcher (kept saved project mappings in $CONFIG_DIR/projects if present)."
}

case "${1:-}" in
  "")
    install_files copy
    ;;
  --link)
    install_files link
    ;;
  --uninstall)
    uninstall_files
    ;;
  -h|--help)
    usage
    ;;
  *)
    echo "Unknown option: $1" >&2
    usage >&2
    exit 1
    ;;
esac
