#!/usr/bin/env bash
# Install the global rules, the critic agent and the skills for Codex on Linux, macOS or WSL.
# Safe to run again. It updates the agent and skills and never replaces an existing AGENTS.md.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
codex_home=${CODEX_HOME:-$HOME/.codex}
skills="$HOME/.agents/skills"

mkdir -p "$codex_home/agents" "$skills"

if [ -s "$codex_home/AGENTS.md" ]; then
  echo "kept      $codex_home/AGENTS.md (compare it with $here/home/AGENTS.md)"
else
  cp "$here/home/AGENTS.md" "$codex_home/AGENTS.md"
  echo "installed $codex_home/AGENTS.md"
fi

cp "$here/home/agents/critic.toml" "$codex_home/agents/critic.toml"
echo "installed $codex_home/agents/critic.toml"

for dir in "$here"/skills/*/; do
  name=$(basename "$dir")
  mkdir -p "$skills/$name"
  cp "$dir/SKILL.md" "$skills/$name/SKILL.md"
  echo "installed $skills/$name"
done
