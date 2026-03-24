# Generic Autoresearch Loop

This repo is a minimal ralph-style loop setup for OpenCode following https://github.com/karpathy/autoresearch.

## test

Run one iteration:

```bash
./ralph-once.sh
```

Run multiple iterations:

```bash
./afk-ralph.sh 5
```

Optional agent selection:

```bash
./afk-ralph.sh 5 build
```

Sticky session mode (reuse the same OpenCode session across iterations):

```bash
./afk-ralph.sh 5 build --sticky-session
```

## Notes

- Completion marker: `<promise>COMPLETE</promise>`
- If this folder is not a git repository, scripts automatically instruct the agent to skip commit.
- `--sticky-session` applies `--continue` after the first iteration.
- You can set sticky mode with env var too: `STICKY_SESSION=1 ./afk-ralph.sh 5`
- To force no-commit mode even inside a git repo:

```bash
RALPH_NO_COMMIT=1 ./afk-ralph.sh 5
```
