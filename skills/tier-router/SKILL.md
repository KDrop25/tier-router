---
name: tier-router
description: Route each part of a multi-step task (code, debug, plan, review, research) to the cheapest model tier that keeps quality, and re-route at checkpoints. Skip for one-step tasks.
---

# tier-router

Goal: **lowest tokens, same quality.** Cheap tiers do mechanical work, strong tiers plan and check, and nobody verifies their own change. Never trade correctness for cost. The router must cost less than the work it routes: one-step or trivial tasks skip it entirely.

## 1. Classify (no tools, 10 seconds)
Score 0-2 each: **ambiguity** (specified / some judgment / approach unknown), **blast radius** (reversible / one module / billing, auth, data, deploy, public API, irreversible), **novelty** (pattern exists / adapt / unfamiliar), **verification** (tests prove it / partial / human only).
Sum 0-1 → scout. 2-4 → builder. 5-8 → planner (blast 0-1) or architect (blast 2).
**Blast radius 2 overrides everything:** architect plans it and the human reviews before any edit.

## 2. Split, then delegate
Run each part on its own tier, independent parts in parallel, with a self-contained brief (goal, constraints, files, done-criteria, return shape). Never forward the whole conversation.

| Part | Agent (tier) |
|---|---|
| find, grep, summarize | `scout` (fast) |
| run a command or test suite | `runner` (fast) |
| one-file fix, known cause, a check exists | `quickfix` (fast), one attempt |
| implement an agreed plan | `builder` (mid) |
| plan reversible work | `planner` (strong, read-only) |
| unknown cause of a failure | `debugger` (strong) |
| review someone else's change | `verifier` (strong, never the author) |
| blast radius 2 decision/plan | `architect` (top, read-only) |

The profile decides each tier's model and effort (see README). Frontend/UI parts: delegate to `builder` with a per-call `model` of the strongest tier your profile allows, plus your frontend design skill.

## 3. Token rules (every call)
- Brief says what to return and its cap (the agents already cap at 12-50 lines). Ask for `file:line` facts and verdicts, never file dumps or diffs.
- Read line ranges. Do not re-read what the parent already has; pass excerpts or `file:line` instead.
- Batch independent calls in one message. No polling.
- Raise effort per call only when reasoning is the bottleneck (unknown cause, blast radius 2, a retry after a failed check); first try a sharper brief that names the risk.
- Fast-tier agents never get raised effort.

## 4. Re-route at checkpoints (plan approved, agent returned, verdict in, new fact)
Score only the **next** part; announce a switch in one line: `Re-route: builder -> debugger (cause unknown)`. Say nothing if nothing changed.
- **Up:** unknown cause → debugger; billing/auth/data/deploy found → architect and stop for the human; quickfix or scout cannot finish → builder; builder fails a check once → retry with the failure spelled out, or planner if the plan looks wrong; fails twice → architect; verifier finds an unexplained BLOCKER → architect.
- **Down:** plan approved → builder, not the planner; a part turns into a lookup or test run → scout/runner; a retry passed → the next part returns to its own tier.
- **Never down:** inside a running part; on anything that ships, publishes or is sent to someone (verify with `verifier` even if tests pass); on a part that already failed at that tier.

## 5. Fable is optional and off by default
No agent uses Fable unless the user installed with `FABLE=architect`. Never pass `model: fable` on a call unless the user asked for it in this task.

## 6. Limits
Claude cannot change its own session model or effort; the main session stays as the user set it and only routes. The details, brief template and anti-patterns are in `references/playbook.md` (read on demand, not for trivial tasks).
