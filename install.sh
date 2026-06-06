#!/bin/bash
# Run on any new machine to symlink skills into ~/.claude/skills/
set -e
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SOURCE="$DOTFILES_DIR/claude/skills"
SKILLS_DEST="$HOME/.claude/skills"
mkdir -p "$SKILLS_DEST"
for skill_dir in "$SKILLS_SOURCE"/*/; do
  skill_name=$(basename "$skill_dir")
  dest="$SKILLS_DEST/$skill_name"
  if [ -d "$dest" ]; then
    echo "Skipping (exists): $skill_name"
  else
    ln -s "$skill_dir" "$dest"
    echo "Linked: $skill_name"
  fi
done
echo "Done. Skills: $(ls "$SKILLS_DEST" | tr '\n' ' ')"
