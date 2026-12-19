#!/usr/bin/env bash
# Adds the Flutter Engineering Guide to a project:
#   - the short rules, in AGENTS.md between two marker lines
#   - the full guide, as a skill in .agents/skills, linked from .claude/skills
#
# Usage: install.sh [project folder] [version]
#   project folder: the current folder if you leave it out
#   version: a tag such as v0.1.0. Left out, the script uses the copy of the guide
#            next to it, or downloads the latest one.
# Run it again to update. Text outside the marker lines is never changed.
set -euo pipefail

repo="SIRAHIN/flutter_fast"
name="flutter-expart-feature-fast"
begin="<!-- $name:start -->"
end="<!-- $name:end -->"

project="$(cd "${1:-.}" && pwd)"
if [ ! -f "$project/pubspec.yaml" ]; then
  echo "No pubspec.yaml in $project. Give the root of a Flutter project." >&2
  exit 1
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Use the copy next to this script, unless a version is named or there is none.
version="${2:-}"
source="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)/skills/$name"
if [ -n "$version" ] || [ ! -f "$source/SKILL.md" ]; then
  if ! curl -fsSL "https://codeload.github.com/$repo/tar.gz/${version:-main}" \
    -o "$work/guide.tar.gz"; then
    echo "Could not download ${version:-the latest version} of the guide." >&2
    exit 1
  fi
  mkdir "$work/guide"
  tar -xzf "$work/guide.tar.gz" -C "$work/guide" --strip-components=1
  source="$work/guide/skills/$name"
fi

# 1. The rules, between the markers.
agents="$project/AGENTS.md"
touch "$agents"
if grep -qF "$begin" "$agents" && ! grep -qF "$end" "$agents"; then
  echo "$agents has the start marker but not the end marker. Fix it first." >&2
  exit 1
fi
{
  echo "$begin"
  cat "$source/assets/AGENTS.md"
  echo "$end"
} > "$work/block"
if grep -qF "$begin" "$agents"; then
  awk -v begin="$begin" -v end="$end" -v block="$work/block" '
    $0 == begin { while ((getline line < block) > 0) print line; skip = 1 }
    !skip { print }
    $0 == end { skip = 0 }
  ' "$agents" > "$work/agents"
else
  { cat "$agents"; [ ! -s "$agents" ] || echo; cat "$work/block"; } > "$work/agents"
fi
cat "$work/agents" > "$agents"
echo "Wrote the rules to AGENTS.md"

# 2. The skill.
skill="$project/.agents/skills/$name"
rm -rf "$skill"
mkdir -p "$project/.agents/skills" "$project/.claude/skills"
cp -R "$source" "$skill"
link="$project/.claude/skills/$name"
if [ -L "$link" ] || [ ! -e "$link" ]; then
  ln -sfn "../../.agents/skills/$name" "$link"
  echo "Added the skill to .agents/skills and .claude/skills"
else
  echo "Added the skill to .agents/skills. Left $link as it is, since it is not a link."
fi

# 3. Claude Code skips AGENTS.md when a CLAUDE.md exists and does not import it.
for file in CLAUDE.md .claude/CLAUDE.md; do
  if [ -f "$project/$file" ] && ! grep -q 'AGENTS\.md' "$project/$file"; then
    import="@AGENTS.md"
    [ "$file" = "CLAUDE.md" ] || import="@../AGENTS.md"
    echo "Claude Code reads $file and not AGENTS.md. Add this line to it: $import"
  fi
done
