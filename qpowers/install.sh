#!/usr/bin/env bash
# Install qpowers into an OpenCode config directory: its agents, commands, the
# context-guard plugin, the shared rules (as qpowers-RULES.md) and, unless --no-skills,
# its skills. Run it again to update; it overwrites only qpowers' own files.
#
#   bash install.sh [<config-dir>] [--no-skills]
#
# <config-dir> defaults to $OPENCODE_CONFIG_DIR, else ~/.config/opencode. Use
# --no-skills when the skills come from `npx skills add` instead.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
dir="" skills=1
for arg in "$@"; do
  case $arg in
    --no-skills) skills=0 ;;
    -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
    *) dir=$arg ;;
  esac
done
dir="${dir:-${OPENCODE_CONFIG_DIR:-$HOME/.config/opencode}}"

mkdir -p "$dir/agents" "$dir/commands" "$dir/plugins"
install -m 0644 "$here"/agents/qpowers-*.md "$dir/agents/"
install -m 0644 "$here"/commands/qpowers-*.md "$dir/commands/"
install -m 0644 "$here/plugins/context-guard.ts" "$dir/plugins/context-guard.ts"
install -m 0644 "$here/RULES.md" "$dir/qpowers-RULES.md"

if [ "$skills" = 1 ]; then
  mkdir -p "$dir/skills"
  for s in "$here"/skills/qpowers-*/; do
    name="$(basename "$s")"
    rm -rf "${dir:?}/skills/$name"
    cp -r "$s" "$dir/skills/$name"
  done
fi

cat <<EOF
qpowers installed in $dir
Add the shared rules to that directory's opencode.json(c) "instructions", for example:
  "instructions": ["$dir/qpowers-RULES.md"]
(qpowers/opencode.example.jsonc shows a full local-model setup.)
EOF
