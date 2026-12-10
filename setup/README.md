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
   > Create a Gemini Agent Skill named `commit-progression-changelog-builder` and save it as `.gemini/skills/commit-progression-changelog-builder/SKILL.md`. The skill must inspect the current Git repository, understand staged code changes, and generate a meaningful 2–3-line development progression summary. Automatically update `CHANGELOG.md` while preserving its existing format and history. Include a keylogger development and security report whenever relevant. Validate changes, preserve unstaged files, and generate a meaningful Conventional Commit message. Commit the staged changes and updated changelog, then push to the correct GitHub remote and branch. Never overwrite user changes, expose secrets, invent test results, or force-push. Make the skill reusable across compatible AI coding agents and ensure it can be discovered and activated in Gemini CLI.
