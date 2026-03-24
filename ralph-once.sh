#!/usr/bin/env bash
set -euo pipefail

agent="${1:-build}"

if ! command -v opencode >/dev/null 2>&1; then
  echo "Error: opencode is not installed or not in PATH." >&2
  exit 1
fi

for required in program.md tasks.tsv journal.md; do
  if [ ! -f "$required" ]; then
    echo "Error: missing $required in $(pwd)" >&2
    exit 1
  fi
done

if [ "${RALPH_NO_COMMIT:-0}" = "1" ]; then
  commit_step="6. Do not commit changes in this run."
elif git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  commit_step="6. Commit the change."
else
  commit_step="6. Do not commit (this directory is not a git repo)."
fi

prompt=$(cat <<EOF
@program.md @tasks.tsv @journal.md
1. Read the program and current task state.
2. Pick the highest-priority pending task.
3. Do EXACTLY one task.
4. Run the task's acceptance command.
5. Update tasks.tsv and journal.md.
${commit_step}
If no pending tasks remain, print exactly: <promise>COMPLETE</promise>
EOF
)

opencode run --agent "$agent" --dir "$(pwd)" "$prompt"
