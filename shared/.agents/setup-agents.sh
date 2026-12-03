#!/usr/bin/env zsh

SETUP_SHELL_SCRIPT_DIR="$(dirname "$0")"
source "$SETUP_SHELL_SCRIPT_DIR/../../utils.sh"

setup_agent_skills() {
  local ROOT_DIR=$1
  source "$ROOT_DIR/utils.sh"

  if command -v openspec >/dev/null 2>&1; then
    echo "Updating OpenSpec"
    openspec install
    openspec config set telemetry.enabled false
    openspec init --tools pi --scope project
    rm -rf "$ROOT_DIR/openspec"
    rsync -a "$ROOT_DIR/.agents/" "$ROOT_DIR/shared/.agents/"
    rm -rf "$ROOT_DIR/.agents"
  else
    echo "Installing OpenSpec"
    curl -fsSL https://openspec.dev/cli/install.sh | OPENSPEC_INSTALL_DIR="$HOME/bin" sh
    "$HOME/bin/openspec" config set telemetry.enabled false
    "$HOME/bin/openspec" init --tools pi --scope project
    rm -rf "$ROOT_DIR/openspec"
    rsync -a "$ROOT_DIR/.agents/" "$ROOT_DIR/shared/.agents/"
    rm -rf "$ROOT_DIR/.agents"
  fi

  for skill_dir in "$ROOT_DIR/shared/.agents/skills/"*/; do
    local skill_name=$(basename "$skill_dir")
    local dest_dir="$HOME/.agents/skills/$skill_name"
    safe_create_folder "$dest_dir"
    cp -r "$skill_dir"/* "$dest_dir/"
  done


}
