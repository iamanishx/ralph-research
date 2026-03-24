# Generic Autoresearch Program

This folder is a reusable, agent-first setup for arbitrary software tasks.

## Mission

Continuously process tasks from `tasks.tsv` with minimal human supervision.

## Files

- `tasks.tsv` — source of truth for task queue and status.
- `checks.sh` — project-level validation helper.
- `journal.md` — append-only experiment/task log.

## Task Schema (`tasks.tsv`)

Columns (tab-separated):

`id\tstatus\tpriority\ttask\tacceptance\tnotes`

- `status`: `pending`, `in_progress`, `completed`, `blocked`, `cancelled`
- `priority`: `high`, `medium`, `low`
- `acceptance`: shell command that must pass for completion

## Operating Loop

1. Read `tasks.tsv` and pick the highest-priority `pending` task.
2. Mark it `in_progress`.
3. Implement the smallest change that satisfies the task.
4. Run the task's `acceptance` command.
5. If acceptance passes:
   - mark task `completed`
   - append a short entry to `journal.md`
6. If acceptance fails:
   - try one focused fix and rerun acceptance
   - if still failing, mark task `blocked` with the reason in `notes`
   - append the failure context to `journal.md`
7. Repeat until no `pending` tasks remain.

## Safety Rules

- Never use destructive git commands (`reset --hard`, force push, etc.).
- Never commit secrets (`.env`, private keys, credentials).
- Do not install new dependencies unless the task explicitly requires it.
- Ask for human input only when blocked by missing credentials or ambiguous, high-risk actions.

## Completion Rule

A task is only `completed` after its `acceptance` command exits successfully.
