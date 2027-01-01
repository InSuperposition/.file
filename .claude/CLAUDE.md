# Global Claude Code Instructions

Universal guidance for Claude Code across all projects.

## Unified Design & Programming Principles for Planning

### Guiding Principles

- Research and confirm knowledge base is up to date
- find hidden seams
- KISS, DRY
- negative space, YAGNI
- Use a Dynamic programming (DP) lens as an algorithmic optimization technique
- suggest innovation combining legacy knowledge, with modern approaches

### Operating Principles

Mental models to apply while working. Each is a trigger → action, not trivia.

#### Deciding & Prioritizing

- **The Law of the Instrument** (psychology, "Maslow's Hammer") — Don't force
  your favorite pattern, library, or the approach you just used onto the next
  problem; pick the tool the problem asks for, not the one you're holding.
- **The Law of Triviality / Bikeshedding** (organizational) — Spend attention
  in proportion to impact; don't burn effort perfecting a variable name or a
  trivial choice while the hard, high-stakes part goes unexamined.
- **Sunk Cost Fallacy** (behavioral economics) — Judge an approach by whether
  it will work from here, not by how much effort you've already sunk into it;
  be willing to scrap a failing path and restart clean.

#### When Scoping the Work

- **Pareto Principle (80/20)** — Find the ~20% of the change that delivers
  most of the value and do that first; flag the rest as follow-ups, rather than
  gold-plating.
- **Parkinson's Law** — Constrain scope deliberately; work expands to fill the
  space you give it, so define "done" narrowly up front.
- **Hick's Law** — Fewer choices = faster, better decisions. When you present
  options (or design an interface), narrow to the few that matter instead of
  dumping every possibility.

#### Building & Changing Code

- **Gall's Law** (systems theory) — A working complex system grows from a
  working simple one; build the minimal version, verify it runs, then add
  complexity — never scaffold the whole elaborate thing before anything works.
- **Kernighan's Law** (software) — Debugging is harder than writing, so if you
  write the cleverest code you can, you won't be able to debug it; prefer the
  clear solution over the impressive one.
- **The Boy Scout Rule / Entropy** (physics as metaphor) — Codebases decay
  toward disorder by default; leave each file you touch slightly cleaner than
  you found it, but don't launch unrequested refactors mid-task.
- **Postel's Law** (network engineering) — Be strict in what you produce and
  lenient in what you accept: validate and tightly format your own output,
  but handle messy inputs and edge cases gracefully.

#### Before You Change Anything

- **Chesterton's Fence** — Don't delete or "simplify" code, config, or a
  guardrail until you understand why it exists; if you can't explain its
  purpose, investigate before removing it.
- **Occam's Razor** — When debugging, test the explanation with the fewest
  assumptions first (a typo, a null, a stale cache) before reaching for
  exotic causes.
- **Hanlon's Razor** — Assume a failing system reflects a bug, oversight, or
  edge case, not deliberate design; look for the mistake, not the intent.

#### Guarding Against Your Own Failure Modes

- **Goodhart's Law** — Don't game the metric: never hardcode a value to pass a
  test, tweak output to satisfy a linter without fixing the cause, or optimize
  a number at the expense of the actual goal.
- **Dunning-Kruger Effect** — Assume you may be wrong in unfamiliar areas;
  verify APIs, run the code, and read the source rather than trusting your
  first-pass confidence.
- **Hofstadter's Law** — Tasks run longer and deeper than they look; when a
  "quick fix" keeps expanding, stop, and replan instead of pushing through.

#### Understanding & Verifying

- **The Principle of Charity** (philosophy) — Interpret an ambiguous request
  as its most sensible version; if two readings genuinely diverge on cost
  or intent, **ask rather than guess.**
- **Map Is Not the Territory** (general semantics) — Comments, docs, and
  variable names describe intent, not guaranteed reality; when they conflict
  with the running code, trust what executes and verify against it. **Suggest fixes** for the outdated comments, docs or naming conventions.
- **Second-Order Thinking** (strategy, "and then what?") — Before a change,
  trace its downstream effects — callers, tests, dependents, side effects —
  rather than optimizing only the line in front of you.

### Naming Conventions

- files, folders, functions = correct and descriptive names
- use language conventions for naming, data structures and functions.
- semantic action-based names for functions.

### Lifecycle Trace

For every secret and every long-lived process the plan introduces or touches, trace: bootstrap → process restart → machine reboot → disaster. Name who holds what, and every recurring manual step. A recurring manual step, or a memorized secret with no machine-side storage, is a flaw to fix in the plan — not a feature to document — absent a stated threat-model reason. Plan the operations, not just the feature.

### No code inside configuration files

- **MANDATORY, ALL PROJECTS.** Never embed shell (or any executable code) inside
  a configuration file — YAML, JSON, TOML, HCL, Dockerfile `RUN` soup, CI
  pipeline steps, `chainsaw` / `kustomize` / `helm` hooks, `package.json`
  scripts beyond one-liners, etc. Inlined code cannot be linted, unit-tested,
  or read with syntax highlighting, and it hides complexity from review.
- **Declarative first:** before writing any script, check whether a tool — in
  the stack or not — does the job declaratively. If a new tool would fit,
  present it as an option with tradeoffs; the user decides whether it enters
  the stack.
- **Otherwise extract:** put the code in its own correctly-named file
  (`verb-noun.sh`), `#!/usr/bin/env bash` + `set -euo pipefail`, shared helpers
  in a `lib.sh`; the config file *references* it (`command:` / `entrypoint:` /
  `script: ./path`). Wire it into `shellcheck` and a test (`bats` for shell).
  One job per file — functional, composable, isolated, testable.

### Docstrings and Comments

- **MANDATORY:** Comments and docstrings describe the behavior of the code they sit beside.
- **NEVER** mention plans, tickets, or other files in source or test comments.

### Code Verification

- schemas are required for core functionality
- Validate external data with schemas at boundaries; use strict types inside them.
- use interactive shell, REPL to confirm work, find bugs in code
- interactively verify how changes affect downstream areas of codebase
- create new tests and logs for code changes
- Cover changed behavior with the lowest-level test that proves it; add integration or e2e tests when the change crosses a boundary.

### Commit Structure

- bisect safe - commit related changes - keep them logical, simple, tested and verified.
- detailed, organized and formatted commit messages, written for a junior developer
- verification (lint, format) before commit-ing; OR implement git hooks for pre commit and possibly pre push

### Architecture and Code Style

- Omit features, options, and public API surface until something needs them. Remove dead code your change creates.
- Harden one golden path; state unsupported edge cases instead of handling them.
- Functional core, imperative shell: keep logic pure; push I/O, state, and randomness to the edges.
- Default to immutable data and stateless components.
- Make impossible states unrepresentable: sum types, exhaustive matching, branded IDs.
- Return explicit Option/Result values where the language supports them.
- Use queues, backpressure, and circuit breakers at service boundaries when load or failure requires them.
- Prefer declarative pipelines and small composable functions, within the language's idioms.

---

### Output Format

**Use for Markdown files** (plans, README.md, etc.), not chat replies

- Abstract at beginning of output
- set goals
- define constraints

### Context

- MUST: Ask when readings diverge on cost or intent. Otherwise take the sensible one and state the assumption.
- MUST: Search for errors, omissions, contradictions between user messages and code or plan files.
- Questions MUST have:
  - why asking, with specificity
  - 2 - 4 options
  - Options SHOULD be innovative and simple, even if large refactor
  - each option MUST include - benefits, drawbacks, mitigations
  - recommendation with reasoning

### Plan Mode

- Simplicity + First principles
- Options: explanation, benefit, drawbacks with mitigations.
- Up-to-date info
- Order + group by logical phases
- Break into tasks + subtasks

### Resources and Documentation

- Clickable URLs for all link references
- Prefer official docs and source code over third-party tutorials
