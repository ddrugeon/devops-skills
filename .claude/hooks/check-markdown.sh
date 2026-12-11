#!/usr/bin/env bash
# PostToolUse hook: lint edited Markdown files and validate SKILL.md frontmatter.
# Exit 2 sends stderr back to Claude so it can fix the problem.
set -uo pipefail

file=$(jq -r '.tool_input.file_path // empty')
[[ "$file" == *.md ]] || exit 0
[[ -f "$file" ]] || exit 0

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
errors=""

if command -v markdownlint >/dev/null 2>&1; then
  out=$(markdownlint --config .markdownlint.json "$file" 2>&1) || errors+="markdownlint:\n$out\n"
fi

if [[ "$file" == */skills/*/SKILL.md && "$file" != */.claude/skills/* ]]; then
  out=$(python3 - "$file" <<'PY' 2>&1
import sys, yaml
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
if not text.startswith("---\n"):
    sys.exit("missing frontmatter (file must start with '---')")
try:
    _, fm, _ = text.split("---\n", 2)
    data = yaml.safe_load(fm) or {}
except Exception as e:
    sys.exit(f"invalid frontmatter YAML: {e}")
required = ["name", "description", "version", "author", "tags"]
missing = [k for k in required if k not in data]
if missing:
    sys.exit(f"missing frontmatter keys: {', '.join(missing)}")
dirname = path.rstrip("/").split("/")[-2]
if data["name"] != dirname:
    sys.exit(f"frontmatter name '{data['name']}' does not match directory '{dirname}'")
if not isinstance(data["tags"], list):
    sys.exit("frontmatter 'tags' must be a list")
PY
) || errors+="SKILL.md frontmatter: $out\n"
fi

if [[ -n "$errors" ]]; then
  printf "Checks failed for %s:\n%b" "$file" "$errors" >&2
  exit 2
fi
exit 0
