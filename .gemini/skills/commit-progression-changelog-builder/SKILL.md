---
name: commit-progression-changelog-builder
description: >-
  Inspects the current Git repository and staged changes, validates code and
  secrets, generates a 2-3-line development progression summary, updates
  CHANGELOG.md while preserving existing format and history, adds a keylogger
  development and security report when relevant, generates a Conventional
  Commit message, commits staged changes and CHANGELOG.md safely without
  touching unstaged files, and pushes to the target GitHub remote and branch.
  Use when the user asks to commit staged changes, build a commit progression
  changelog, summarize staged development progress, or update CHANGELOG.md and
  push to GitHub.
compatibility: >-
  Requires Git and shell access. Designed for Gemini CLI and compatible with
  Agent Skills-compliant AI coding agents.
---

# Commit Progression & Changelog Builder

Automates a safe, auditable Git progression workflow: inspect staged changes, validate quality and security, summarize development progress in `CHANGELOG.md`, include a keylogger development and security report when relevant, create a Conventional Commit, and push to the configured GitHub remote and branch.

---

## Core Guardrails (Non-Negotiable)

- **Preserve unstaged and untracked files**: Never run `git add .`, `git add -A`, `git checkout --`, `git restore`, `git reset --hard`, or `git clean`. Only commit what the user staged plus explicit updates to `CHANGELOG.md`.
- **Never overwrite user changes**: If `CHANGELOG.md` has unstaged edits from the user, inspect them first and merge around them rather than overwriting.
- **Never expose secrets**: Scan staged diffs and inspected logs for API keys, tokens, passwords, private keys, credentials, or `.env` values. If found, stop immediately without printing raw secret values, warn the user, and do not commit or push.
- **Never invent test results**: Only report checks, builds, or tests you actually ran after the final edit and directly observed. If no tests were run or available, state that explicitly.
- **Never force-push**: Never use `git push --force`, `git push -f`, or destructive history rewrites (`git commit --amend` on shared history, `git rebase` without explicit request).

---

## Workflow

### Step 1: Inspect Repository State & Staged Changes

Run read-only Git checks to understand the repository context:

```bash
git rev-parse --is-inside-work-tree
git status --short
git branch --show-current
git remote -v
git log -n 5 --oneline --decorate
git diff --cached --stat
git diff --cached --name-status
```

1. **Staged-change gate**: Run `git diff --cached --name-only`. If nothing is staged, **stop** and ask the user to stage the intended files with `git add <file>...` first.
2. **Detached HEAD check**: If `git branch --show-current` is empty, stop and confirm the target branch with the user before committing or pushing.
3. **Record unstaged/untracked state**: Note any unstaged (`git diff --name-only`) or untracked (`git ls-files --others --exclude-standard`) files so you verify they remain untouched throughout the workflow.
4. **Analyze staged diff**: Read `git diff --cached` thoroughly to understand the exact purpose, scope, and behavioral impact of the staged code changes.

### Step 2: Validate Changes & Scan for Secrets

1. **Secret & sensitive data check**:
   - Inspect `git diff --cached` for hardcoded secrets, tokens, private keys (`-----BEGIN ... PRIVATE KEY-----`), connection strings, or accidentally staged credential files (`.env`, `*.pem`, `*.key`, `credentials.json`).
   - Check whether binaries or raw log artifacts (e.g., `*.exe`, `*.log`) were unintentionally staged; flag them to the user if they look unintended.
   - If any secret is detected, abort before modifying `CHANGELOG.md` or committing, report the file and line location with the secret redacted, and ask the user to remove/rotate it.
2. **Change validation**:
   - Run relevant, non-destructive validation checks for the staged files if available in the repository (for example: project test scripts, linters, type checks, or syntax compilation such as `python -m py_compile` or `g++ -fsyntax-only`).
   - Do not modify source code outside `CHANGELOG.md` to fix failing checks without asking the user; if validation fails, report the observed error and stop.
   - If no test suite or validator exists for the staged changes, explicitly note `"Validation: No automated test suite configured; reviewed staged diff directly."`

### Step 3: Check Keylogger Relevance & Prepare Security Report

Determine whether keylogger development or security telemetry is relevant to this repository or commit:

- **Relevant if**:
  - Staged files touch keylogger source, docs, or configs (e.g., paths matching `*keylog*`, Windows hook APIs such as `SetWindowsHookEx` / `WH_KEYBOARD_LL`, or input-capture scripts), **OR**
  - The repository contains an active keylogger log directory (such as `keylogger/Windows/logs/` or `**/logs/*.log`) with recent `.log` session files updated during this development cycle.
- **When relevant**:
  1. Inspect the relevant staged code changes and, if present, the newest `.log` file (without dumping raw keystrokes or secrets).
  2. Draft a concise **Keylogger Development & Security Report** (2–4 lines) covering:
     - **Development correlation**: Whether recent keylogger changes or session log activity align with the staged commit work (reconstructing backspace/newline markers mentally rather than copying raw capture text).
     - **Security & hygiene check**: Confirm no passwords, tokens, PII, or credentials are exposed in logs or source; verify raw `.log` / compiled `.exe` files are not accidentally staged; and note authorized-use / defensive security posture (e.g., hook cleanup, file permissions, absence of covert exfiltration).
- **When not relevant**: Omit the Keylogger Development & Security Report section completely (do not invent or force keylogger commentary into unrelated repositories).

### Step 4: Generate 2–3-Line Development Progression Summary

Synthesize `git diff --cached` and recent commit history into a clear, factual **2–3-line** summary:

- **Line 1 (What changed)**: Concrete summary of the staged additions, fixes, or refactors.
- **Line 2 (Progression & purpose)**: How this advances the codebase from the prior commit(s) and why it was made.
- **Line 3 (Validation / impact, optional)**: Observed validation outcome or operational effect (omit or keep within 3 lines total; never fabricate checks).

### Step 5: Generate a Conventional Commit Message

Construct a meaningful [Conventional Commits](https://www.conventionalcommits.org/) message derived from the staged diff:

- Format: `<type>(<optional-scope>): <imperative summary>`
- Common types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `security`
- Keep the subject line concise (<= 72 characters), lowercase after the colon, imperative mood, and without a trailing period.
- Add a brief body only when multiple distinct changes benefit from bulleted context.

### Step 6: Update `CHANGELOG.md` (Preserving Format & History)

1. **Locate `CHANGELOG.md`**:
   - Check the repository root (`./CHANGELOG.md`) first.
   - If not at the root, check active project subdirectories (for example, `project-template/setup/CHANGELOG.md` if present).
   - If no `CHANGELOG.md` exists anywhere relevant, create `./CHANGELOG.md` with a clean `# Changelog` header and `---` divider.
2. **Preserve existing format and history**:
   - Read the existing `CHANGELOG.md` before editing.
   - Match its existing style (headings, timestamp format, Keep a Changelog sections, or commit-hash progression blocks) and insert the new entry at the top (newest first) immediately below the file header / `---` divider.
   - Never delete, reformat, or rewrite prior changelog entries.
3. **Choose the commit-and-changelog sequence that fits the existing `CHANGELOG.md` convention**:
   - **Pattern A — Commit-Hash Progression Log** (use when `CHANGELOG.md` records exact commit hashes such as `## [<hash>] - <timestamp>` or `docs(changelog):` commits exist in Git history):
     1. Ensure `CHANGELOG.md` is not staged yet (`git reset HEAD -- CHANGELOG.md` if needed).
     2. Commit the staged changes with the generated Conventional Commit message:
        ```bash
        git commit -m "<type>(<scope>): <summary>"
        ```
     3. Capture the new short hash (`git rev-parse --short=7 HEAD`) and previous code commit hash.
     4. Prepend the new entry to `CHANGELOG.md` (preserving existing format), including the hash progression, timestamp, commit message, **2–3-line Development Progression Summary**, and (if relevant) **Keylogger Development & Security Report**.
     5. Stage **only** `CHANGELOG.md` (`git add -- <path-to-CHANGELOG.md>`) and commit it:
        ```bash
        git commit -m "docs(changelog): record progression for <short_hash>"
        ```
   - **Pattern B — Standard Single Commit** (use when `CHANGELOG.md` uses date/version/`[Unreleased]` headings and does not require a post-commit hash):
     1. Prepend the new entry to `CHANGELOG.md` with the current date, Conventional Commit subject/category, **2–3-line Development Progression Summary**, and (if relevant) **Keylogger Development & Security Report**.
     2. Stage **only** `CHANGELOG.md` alongside the user's already-staged files:
        ```bash
        git add -- <path-to-CHANGELOG.md>
        ```
     3. Commit all staged files together with the generated Conventional Commit message:
        ```bash
        git commit -m "<type>(<scope>): <summary>"
        ```

### Step 7: Push to the Correct GitHub Remote and Branch

1. **Resolve remote and branch**:
   - Check the current branch (`git branch --show-current`).
   - Check the configured upstream (`git rev-parse --abbrev-ref --symbolic-full-name @{u}`), or verify GitHub remotes via `git remote -v` (prefer `origin` only if it matches the target GitHub repo; if multiple remotes exist and no upstream is set, confirm with the user).
2. **Check remote sync without force-pushing**:
   ```bash
   git fetch <remote> <branch>
   git status -sb
   ```
   - If the remote branch is ahead or has diverged, **stop** and inform the user so they can pull/rebase/merge safely. Never force-push.
3. **Push safely**:
   ```bash
   git push -u <remote> <branch>
   ```
   - Confirm push success from command output (`git status -sb` / exit code `0`).

### Step 8: Verify State & Report Results

Run `git status --short` and `git log -n 2 --oneline` to confirm:
- Working tree matches expectations (user's unstaged/untracked files were preserved untouched).
- Commit hash(es), branch, and remote push succeeded cleanly.

Provide a concise final report containing:
- Commit hash(es) and generated Conventional Commit message
- Remote and branch pushed to (exact GitHub remote/branch)
- 2–3-line Development Progression Summary added to `CHANGELOG.md`
- Keylogger Development & Security Report (only if relevant)
- Exact validation checks run (or explicit note that none were run)
