# Project Template

Reusable boilerplate workspace with an agent commit-progression skill, local keylogger log directory, starter source folder, `CHANGELOG.md`, and `README.md`.

## Folder Structure

- `.agents/skills/commit-progression-changelog-builder/` — Agent skill (`SKILL.md` and `scripts/update_changelog.py`) for two-commit Git progression, `CHANGELOG.md` updates, and GitHub push.
- `keylogger/Windows/logs/` — Directory where project session `.log` files are stored.
- `src/` — Starter application source directory (`index.html`).
- `CHANGELOG.md` — Commit-by-commit progression and keylogger report log (newest entries first).
- `README.md` — Project overview and workflow instructions.

## Creating a New Project from This Template

1. Copy this folder to your new project directory:
   ```powershell
   Copy-Item -Recurse .\project-template ..\my-new-project
   cd ..\my-new-project
   ```
2. Initialize Git and set your remote repository:
   ```powershell
   git init
   git remote add origin <your-github-repo-url>
   ```
3. Stage your files and run the agent skill:
   ```powershell
   git add .
   ```
   Then ask the agent:
   > Create an Antigravity Agent Skill named `commit-progression-changelog-builder` and save it as `.agents/skills/commit-progression-changelog-builder/SKILL.md` (with any helper scripts in `.agents/skills/commit-progression-changelog-builder/scripts/`). Include valid YAML frontmatter with `name` and `description` so Antigravity automatically discovers and activates it. The skill must inspect the current Git repository and staged code changes, prompt for or generate a meaningful commit message, commit the staged changes without touching unstaged files, update `CHANGELOG.md` while preserving its existing format and history (including a 3–4 line Progression Summary and a 3–4 line Keylogger Report from `keylogger/Windows/logs/` when relevant), create a separate changelog commit, and push to the configured `origin` remote and branch. Never overwrite user changes, expose secrets, invent test results, or force-push. If this skill is kept inside a nested template folder (such as `project-template/setup/.agents/skills/`), also add `.agents/skills.json` at the repository root pointing to that skills directory.