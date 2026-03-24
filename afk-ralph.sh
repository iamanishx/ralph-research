#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $0 <iterations> [agent] [--sticky-session]" >&2
  echo "Example: $0 20 build --sticky-session" >&2
}

positionals=()
sticky_session="${STICKY_SESSION:-0}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --sticky-session)
      sticky_session=1
      shift
      ;;
    --no-sticky-session)
      sticky_session=0
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    --)
      shift
      while [ "$#" -gt 0 ]; do
        positionals+=("$1")
        shift
      done
      ;;
    -*)
      echo "Error: unknown option '$1'" >&2
      usage
      exit 1
      ;;
    *)
      positionals+=("$1")
      shift
      ;;
  esac
done

if [ "${#positionals[@]}" -lt 1 ] || [ "${#positionals[@]}" -gt 2 ]; then
  usage
  exit 1
fi

iterations="${positionals[0]}"
agent="${positionals[1]:-build}"
sleep_seconds="${SLEEP_BETWEEN_RETRIES:-20}"

if ! command -v opencode >/dev/null 2>&1; then
  echo "Error: opencode is not installed or not in PATH." >&2
  exit 1
fi

if ! [[ "$iterations" =~ ^[0-9]+$ ]] || [ "$iterations" -le 0 ]; then
  echo "Error: iterations must be a positive integer." >&2
  exit 1
fi

if [ "$sticky_session" != "0" ] && [ "$sticky_session" != "1" ]; then
  echo "Error: sticky_session must be 0 or 1." >&2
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

if [ "$sticky_session" = "1" ]; then
  echo "Sticky session mode enabled: using --continue after iteration 1."
fi

for ((i=1; i<=iterations; i++)); do
  echo "=== Iteration $i/$iterations (agent=$agent) ==="

  run_cmd=(opencode run --agent "$agent" --dir "$(pwd)")
  if [ "$sticky_session" = "1" ] && [ "$i" -gt 1 ]; then
    run_cmd+=(--continue)
  fi
  run_cmd+=("$prompt")

  if ! out=$("${run_cmd[@]}" 2>&1); then
    echo "$out"
    echo "Iteration failed. Retrying in ${sleep_seconds}s..."
    sleep "$sleep_seconds"
    continue
  fi

  echo "$out"

  if [[ "$out" == *"<promise>COMPLETE</promise>"* ]]; then
    echo "All tasks complete after $i iteration(s)."
    exit 0
  fi
done

echo "Reached iteration cap ($iterations)."
