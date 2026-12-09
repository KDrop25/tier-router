# tier-router playbook (read on demand)

## Brief template
```
Goal: <one sentence>
Context: <only what the agent cannot find itself; file:line refs>
Constraints: <style, do-not-touch, blast-radius limits>
Done when: <check that proves it>
Return: <verdict | file:line facts | changed files + check result>, max <N> lines
```

## Anti-patterns
- Routing a one-step task (the router costs more than the work).
- Letting the builder verify its own change, or retrying a fast-tier agent instead of promoting the part.
- Sending file contents back through the parent; use `file:line`.
- Raising effort on lookup work; stacking "think harder" text (it does nothing in a subagent).
- Letting a cheap tier take an architectural cut at blast radius 2.
- Loading this playbook or the README for a trivial task.

## Quality gates that never get skipped
Tests/lint named in the brief, a different agent for verification of anything that ships, human review for blast radius 2, rollback stated for deploys.

## Example routings
- *Rename a function across 20 files, tests exist:* builder (or quickfix per file batch) + runner. No planner.
- *Flaky test, cause unknown:* debugger → builder (fix from the confirmed cause) → verifier.
- *Add payment webhook:* architect (plan, human review) → builder → verifier (+ human sign-off).
- *"Where is the retry logic?":* scout only.
- *Docs for a finished feature:* builder, verifier checks the claims against the code.
