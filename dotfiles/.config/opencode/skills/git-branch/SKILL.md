---
description: Create a new git branch with conventional naming (bug/feature/doc/refactor)
argument-hint: "<branch-name>"
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git checkout:*), Bash(git log:*)
---

## Arguments

The `$ARGUMENTS` parameter contains the branch name (without the type prefix).

## Context

- Current git status: !`git status`
- Current branch: !`git branch --show-current`
- Recent branches: !`git branch -a | head -20`

## Your task

Create a new git branch with conventional naming.

### Steps

1. **Ask the user** what type of branch this is:
   - `feat` — new feature
   - `fix` — bug fix
   - `docs` — documentation changes
   - `refactor` — code refactoring

2. **Ask the user** for the scope (optional, but recommended):
   - Examples: `auth`, `ui`, `api`, `database`, `config`
   - Can be empty if the change is broad

3. **Use the branch name from `$ARGUMENTS`** as the description part

4. **Build the branch name** using the format: `<type>(<scope>)/<description>`
   - If scope is provided: `feat(auth)/add-login`, `fix(ui)/resolve-404`
   - If no scope: `feat/add-login`, `fix/resolve-404`
   - All lowercase, use hyphens for spaces

5. **Verify the branch doesn't already exist** using `git branch -a`

6. **Create and checkout the new branch** from the current branch using `git checkout -b <branch-name>`

7. **Confirm the branch was created** by showing the current branch with `git branch --show-current`

### Branch naming rules

- Format: `<type>(<scope>)?<description>`
- Type must be one of: `feat`, `fix`, `docs`, `refactor`
- Scope is optional, wrapped in parentheses if provided
- Use lowercase with hyphens for multi-word descriptions
- Keep names concise but descriptive
- Avoid special characters except hyphens, parentheses, and forward slash

### Important

- Do not proceed if there are uncommitted changes — warn the user to commit or stash first
- Ask for the branch type (feat/fix/docs/refactor) before proceeding
- Ask if they want to include a scope (or allow it to be empty)
- Create the branch from the current branch (not main/master)
- If the user provides invalid arguments, explain the expected format and ask again