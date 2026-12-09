# tier-router

A Claude Code skill plus 8 pinned subagents that send each part of a task to the **cheapest model tier that keeps the quality**, and re-route at every checkpoint. Built for the lowest token use without lowering quality:

- Agent descriptions are one line each (they load into every session); the skill file is short, and the long playbook is read only on demand.
- Every agent caps its own return (12-50 lines, `file:line` facts, never file dumps).
- One-step tasks skip routing completely; independent parts run in parallel; nobody verifies their own change; blast-radius-2 work (billing, auth, data, deploy) always goes to the architect and a human.

| Agent | Tier | Default (`lean` profile) |
|---|---|---|
| `scout`, `runner`, `quickfix` | fast | haiku, low |
| `builder` | mid | haiku, medium |
| `planner` | strong | opus, medium |
| `debugger`, `verifier` | strong | sonnet, high |
| `architect` | top | opus, high |

## Install
```bash
git clone https://github.com/KDrop25/tier-router.git && cd tier-router && ./install.sh
PROFILE=balanced ./install.sh     # lean (default) | balanced | max | cost  (profiles/*.tsv)
./verify.sh                       # static check of the installed pins, no API calls
./uninstall.sh                    # moves the files to a backup folder
```
On Windows run the scripts with Git Bash. Open a new Claude Code session afterwards.

## Fable is optional
No profile uses Fable. If you want it for the architect only: `FABLE=architect ./install.sh` (and `FABLE=architect ./verify.sh`). Leave it unset to keep it off.

## Customise
Profiles are tab-separated tables: a rung (`fast|mid|strong|top`) or an agent name, a model, an effort. A row named after an agent overrides its rung. Add your own and install with `PROFILE=<name>`.

## Credit
Started from [NathalieChouLab/model-router-claude](https://github.com/NathalieChouLab/model-router-claude) (MIT) and rewritten for token efficiency: fewer agents, much shorter prompts, capped returns, no Fable by default. Both copyright notices are in `LICENSE`.

MIT licensed.
