---
name: git-tag
description: Bump the semantic version tag by one major, minor, or patch release. Use when the user asks to cut a release, bump the version, or tag a new version.
argument-hint: "<major|minor|patch>"
---

Bump the repo's semantic version tag by one increment and create a new tag.

## Arguments

The `$ARGUMENTS` parameter is the bump level: one of `major`, `minor`, or `patch`.

## Context

- Current branch: !`git branch --show-current`
- Working tree status: !`git status --short`
- Existing tags (highest first): !`git tag --list --sort=-v:refname | head -10`

## Your task

Read the current tag, increment the requested component, and create the new tag.

### Bump rules

Standard semantic versioning — `<major>.<minor>.<patch>`:

| Argument | New version | Reset |
|---|---|---|
| `major` | `major + 1` | `minor` and `patch` → `0` |
| `minor` | `minor + 1` | `patch` → `0` |
| `patch` | `patch + 1` | none |

Examples: `1.4.2` --patch--> `1.4.3`, `1.4.2` --minor--> `1.5.0`, `1.4.2` --major--> `2.0.0`.

### Steps

1. **Validate the argument.** `$ARGUMENTS` must be exactly `major`, `minor`, or `patch` (case-insensitive).
   - If it is missing or anything else, list the three valid values, show the bump rules table, and stop. Do not guess.

2. **Verify the repository state:**
   - Run `git rev-parse --git-dir` to confirm this is a git repo. If not, tell the user and stop.
   - Run `git status --short`. If there are uncommitted changes, warn the user and stop — a tag should point at a clean, committed state.

3. **Find the current version:**

```bash
git describe --tags --abbrev=0 2>/dev/null
```

   - If that fails, fall back to the highest existing tag: `git tag --list --sort=-v:refname | head -1`.
   - If the repo has no tags at all, start from `0.0.0` and say so — the first tag will be `<bump>.0.0` for `major`, or `0.1.0` / `0.0.1` for `minor` / `patch`.

4. **Determine the new version.** Strip any leading `v` and any build/prerelease suffix (`-rc.1`, `+build.5`) before parsing, so you bump the numeric core only. Apply the bump rules table. Keep the `v` prefix if the existing tags used one.

5. **Check the new tag does not already exist:**

```bash
git rev-parse -q --verify "refs/tags/<new-version>"
```

   - If it exists, tell the user and stop. Do not force or delete the existing tag.

6. **Confirm with the user** before creating anything — show the old version, the new version, the component being bumped, and the commit the tag will land on (`git log --oneline -1`).

7. **Create an annotated tag:**

```bash
git tag -a "<new-version>" -m "<new-version>"
```

   - Use an annotated tag (`-a`), not a lightweight one, so the tag carries metadata and is what release tooling expects.

8. **Ask the user** whether to push the tag to the remote. If yes:

```bash
git push origin "<new-version>"
```

   - Do not push without asking.

9. **Confirm the result** with `git tag --list --sort=-v:refname | head -5`.

### Guidelines

- Do **not** use `git push --tags` — that pushes every local tag. Push only the one you just created.
- Do **not** delete, move, or force-update an existing tag without the user explicitly asking.
- Do **not** push the tag before the branch commits are pushed, if the tag points at an unpushed commit.
- Never bump more than one component per run — one argument, one increment.
- If the current tag is not valid semver (e.g. `v1`, `release-2024`), tell the user what you found and ask how to proceed rather than guessing.