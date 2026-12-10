---
name: commit-progression-changelog-builder
description: >-
  Inspects the current Git repository and staged code changes, validates
  changes and scans for secrets, generates a 2-3-line development progression
  summary, updates CHANGELOG.md while preserving its existing format and
  history, includes a keylogger development and security report when relevant,
  creates a Conventional Commit without touching unstaged files, and pushes to
  the target GitHub remote and branch. Use when asked to summarize staged Git
  changes, update CHANGELOG.md from staged work, build a commit progression
  changelog, or commit and push staged changes safely.
compatibility: >-
  Requires Git and shell access. Designed for Gemini CLI skill discovery and
  reusable across Agent Skills-compatible AI coding agents.
---

# Commit Progression & Changelog Builder

Automates a safe, auditable Git progression workflow: inspect staged changes, validate quality and secrets, write a 2–3-line development progression summary to `CHANGELOG.md`, include a keylogger development and security report when relevant, create a Conventional Commit, and push to the configured GitHub remote and branch.

---

## Non-Negotiable Guardrails

- **Preserve unstaged and untracked files**: Never run `git add .`, `git add -A`, `git checkout --`, `git restore`, `git reset --hard`, or `git clean`. Only commit what the user already staged plus explicit updates to `CHANGELOG.md`.
- **Never overwrite user changes**: If `CHANGELOG.md` already has unstaged edits from the user, inspect them first and merge the new entry around them without discarding or rewriting existing lines.
- **Never expose secrets**: Scan staged diffs and inspected logs for API keys, tokens, passwords, private keys, connection strings, or credential files. If found, stop immediately without printing raw secret values, warn the user, and do not commit or push.
- **Never invent test results**: Only report checks, builds, linters, or tests actually run after the final edit and directly observed. If none exist or none were run, state that explicitly.
- **Never force-push**: Never run `git push --force`, `git push -f`, or rewrite shared history (`git commit --amend` on pushed commits, unrequested `git rebase`).

---

## Workflow

### Step 1: Inspect Repository State & Staged Changes

Run read-only Git commands (one per line for cross-shell compatibility across Bash and PowerShell):

```text
git rev-parse --is-inside-work-tree
git rev-parse --show-toplevel
git status --short
git branch --show-current
git remote -v
git log -n 5 --oneline --decorate
git diff --cached --stat
git diff --cached --name-status
```

1. **Staged-change gate**: Run `git diff --cached --name-only`. If nothing is staged, **stop immediately** and ask the user to stage the intended files (`git add <file>...`).
2. **Detached HEAD check**: If `git branch --show-current` returns empty, **stop** and confirm the target branch with the user before committing or pushing.
3. **Snapshot unstaged/untracked files**: Record `git diff --name-only` and `git ls-files --others --exclude-standard` so you can verify at the end that every unstaged and untracked file remained untouched.
4. **Understand the staged diff**: Read `git diff --cached` to understand the intent, scope, and behavioral impact of every staged change.

### Step 2: Validate Changes & Scan for Secrets

1. **Secret & artifact hygiene check**:
   - Inspect `git diff --cached` for hardcoded secrets, tokens, passwords, private keys (`-----BEGIN ... PRIVATE KEY-----`), database/API URLs with embedded credentials, or sensitive files (`.env`, `*.pem`, `*.key`, `credentials.json`).
   - Check whether compiled binaries or raw log files (for example `*.exe`, `*.log`) are staged; if they look unintentional, pause and confirm with the user before committing.
   - If any secret is detected, abort before editing `CHANGELOG.md` or committing, identify the file and line with the secret redacted, and ask the user to remove or rotate it.
2. **Change validation**:
   - Run relevant, non-destructive validation checks for the staged files when available in the repo (such as unit tests, linters, type checks, or syntax checks like `python -m py_compile` or `g++ -fsyntax-only`).
   - Do not modify source files outside `CHANGELOG.md` to fix failing checks without user approval; if a check fails, report the exact failure output and stop.
   - If no automated test suite or validator applies, explicitly record: `Validation: No automated test suite configured; reviewed staged diff directly.`

### Step 3: Keylogger Development & Security Report (When Relevant)

Check whether keylogger development or input-capture telemetry is relevant to the current repository or staged diff:

- **Relevant when**:
  - Staged files touch keylogger source, documentation, build artifacts, or configuration (e.g., paths matching `*keylog*`, Windows hook APIs such as `SetWindowsHookEx` / `WH_KEYBOARD_LL`, or input-capture modules), **OR**
  - The repository contains an active keylogger log directory (such as `keylogger/Windows/logs/`, `setup/keylogger/Windows/logs/`, or `**/logs/*.log` inside a keylogger folder) with recent `.log` files.
- **When relevant**:
  1. Inspect the relevant staged changes and, if present, only the newest `.log` file (mentally reconstructing backspace/newline markers without pasting raw keystroke dumps or secrets).
  2. Write a concise **Keylogger Development & Security Report** (2–4 lines) covering:
     - **Development correlation**: Whether recent keylogger changes or session activity align with the staged commit work.
     - **Security & hygiene posture**: Confirm no passwords, tokens, PII, or credentials appear in inspected diffs/logs; flag if raw `.log` or compiled `.exe` files are staged; note defensive/authorized-use safeguards (hook cleanup, local-only logging, no covert exfiltration).
- **When not relevant**: Omit the Keylogger Development & Security Report completely. Never invent keylogger commentary for unrelated projects.

### Step 4: Generate a 2–3-Line Development Progression Summary

Synthesize `git diff --cached` and recent commit history into a factual **2–3-line** summary:

- **Line 1 (What changed)**: Concrete description of the staged additions, fixes, or refactors.
- **Line 2 (Progression & purpose)**: How this advances the project from prior commits and why the change was made.
- **Line 3 (Validation / impact, optional)**: Observed validation outcome or practical impact (keep strictly within 2–3 lines total; never fabricate results).

### Step 5: Generate a Conventional Commit Message

Construct a meaningful [Conventional Commits](https://www.conventionalcommits.org/) message from the staged diff:

- Format: `<type>(<optional-scope>): <imperative summary>`
- Allowed types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `security`
- Keep the subject line <= 72 characters, lowercase after the colon, imperative mood, with no trailing period.
- Include a short bulleted body only when multiple distinct changes need clarification.

### Step 6: Update `CHANGELOG.md` (Preserving Format & History)

1. **Locate `CHANGELOG.md`**:
   - Check the current working directory (`./CHANGELOG.md`) and Git repository root (`<repo-root>/CHANGELOG.md`), as well as an active project subdirectory if one already maintains `CHANGELOG.md` (for example `setup/CHANGELOG.md`).
   - If no `CHANGELOG.md` exists, create `./CHANGELOG.md` with a `# Changelog` header and `---` divider.
2. **Check for unstaged user edits & preserve history**:
   - Inspect `git diff -- <path-to-CHANGELOG.md>` first. If the user has unstaged edits in `CHANGELOG.md`, keep them intact and merge around them without rewriting existing lines (confirm with the user before staging if those unstaged `CHANGELOG.md` edits should stay unstaged rather than being included in the commit).
   - Read the existing `CHANGELOG.md` and match its existing heading style, timestamp format, line endings, and section structure.
   - Insert the new entry at the top of the entries list (immediately below `# Changelog` / intro / `---` divider, or under `[Unreleased]` if Keep a Changelog style is used). Never delete or rewrite prior entries.
3. **Apply the commit-and-changelog sequence that matches the existing `CHANGELOG.md`**:
   - **Pattern A — Commit-Hash Progression Log** (use when `CHANGELOG.md` tracks commit hashes such as `## [<hash>] - <timestamp>`, states it records commit-by-commit progressions, or `docs(changelog):` commits exist in Git log):
     1. Ensure `CHANGELOG.md` is not staged yet (`git reset HEAD -- <path-to-CHANGELOG.md>` if needed).
     2. Commit the user's staged changes with the generated Conventional Commit message:
        ```text
        git commit -m "<type>(<scope>): <summary>"
        ```
     3. Capture the new short hash (`git rev-parse --short=7 HEAD`) and previous code commit hash (`HEAD~1`, or `HEAD~2` when `HEAD~1` was a changelog commit).
     4. Prepend the progression entry to `CHANGELOG.md` (matching existing format) with the hash progression, timestamp, commit message, **2–3-line Development Progression Summary**, and (if relevant) **Keylogger Development & Security Report**.
     5. Stage **only** `CHANGELOG.md` (`git add -- <path-to-CHANGELOG.md>`) and commit it:
        ```text
        git commit -m "docs(changelog): record progression for <new_short_hash>"
        ```
   - **Pattern B — Standard Single Commit** (use when `CHANGELOG.md` uses date, version, or `[Unreleased]` sections without post-commit hashes):
     1. Prepend the new entry to `CHANGELOG.md` with the current date, Conventional Commit subject, **2–3-line Development Progression Summary**, and (if relevant) **Keylogger Development & Security Report**.
     2. Stage **only** `CHANGELOG.md` (`git add -- <path-to-CHANGELOG.md>`) alongside the user's already-staged files.
     3. Commit all staged files together with the generated Conventional Commit message:
        ```text
        git commit -m "<type>(<scope>): <summary>"
        ```

### Step 7: Push to the Correct GitHub Remote and Branch

1. **Resolve remote and branch**:
   - Use the active branch from `git branch --show-current`.
   - Resolve upstream via `git rev-parse --abbrev-ref --symbolic-full-name "@{u}"` (keep `"@{u}"` quoted for PowerShell compatibility). If no upstream is set, inspect `git remote -v` to identify the GitHub remote: select `origin` when it is the single GitHub remote, or ask the user to confirm if multiple remotes exist or the remote URL does not match GitHub.
2. **Verify remote sync before pushing (never force-push)**:
   ```text
   git fetch <remote> <branch>
   git status -sb
   ```
   - If the remote branch is ahead or has diverged, **stop** and inform the user so they can pull, merge, or rebase safely.
3. **Push**:
   ```text
   git push -u <remote> <branch>
   ```

### Step 8: Final Verification & Summary

Run:

```text
git status --short
git log -n 2 --oneline
```

Confirm that:
- All previously unstaged and untracked files remain untouched.
- The commit(s) and `git push` succeeded cleanly.

Report concisely to the user:
- Commit hash(es) and Conventional Commit message(s)
- Target GitHub remote and branch pushed to
- The 2–3-line Development Progression Summary written to `CHANGELOG.md`
- Keylogger Development & Security Report (only when relevant)
- Exact validation checks executed (or explicit note that none were run)
