---
name: git-tag
description: Create the next semantic-version tag on the current commit and offer to push it. Use when the user asks to tag a version, bump the version, or cut a release.
argument-hint: "[major|minor|patch] [description]"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git fetch:*), Bash(git tag:*), Bash(git log:*), Bash(git branch:*), Bash(git push origin refs/tags/*)
---

Create an annotated version tag on HEAD. Ask before pushing it.

Arguments: $ARGUMENTS

- If the first word is `major`, `minor` or `patch`, that is the bump, and the rest is the description.
- Otherwise the bump is `patch` and everything is the description.

## Steps

1. Gather the state:

   ```bash
   git fetch --tags origin
   git status --short --branch
   git tag --list --sort=-v:refname | grep -E '^v?[0-9]+\.[0-9]+\.[0-9]+$' | head -5
   git tag --points-at HEAD
   ```

   Stop and tell the user if there are uncommitted changes, or if HEAD already has a version tag.

2. Work out the new version from the first tag listed:

   | Bump | From `v1.4.2` |
   |---|---|
   | `major` | `v2.0.0` |
   | `minor` | `v1.5.0` |
   | `patch` | `v1.4.3` |

   Keep the format of the existing tag: the `v` prefix if it has one, and any zero padding. If there are no version tags, start from `v0.0.0`.

3. If there is no description, summarise `git log --oneline <old-tag>..HEAD` in one line.

4. Create the tag. If it already exists, stop. Never move or delete a tag.

   ```bash
   git tag -a '<new-tag>' -F - <<'EOF'
   <new-tag>: <description>
   EOF
   ```

5. Show the old tag, the new tag, its commit and its message. Then ask whether to push it, and wait for the answer. If `git branch -r --contains HEAD` prints nothing, warn that the commit itself has not been pushed.

6. If the user agrees, push only this tag. Never use `git push --tags`.

   ```bash
   git push origin 'refs/tags/<new-tag>'
   ```
