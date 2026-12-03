#!/usr/bin/env bash

set -euo pipefail

# Configuration
notes_dir="$(xdg-user-dir PROJECTS)/notes"
remote="origin"
branch="main"

# Disable interactive authentication prompts.
export GIT_TERMINAL_PROMPT=0

# Enter the notes repository.
cd "$notes_dir" || {
  echo "Failed to enter directory: $notes_dir" >&2
  exit 1
}
# Ensure the directory is a Git repository root.
if [[ ! -e .git ]]; then
  echo "Notes directory is not a Git repository." >&2
  exit 1
fi

# Prevent concurrent synchronization on this machine.
exec 9>"$(git rev-parse --git-path notes-sync.lock)"

if ! flock -n 9; then
  echo "Another synchronization is already running."
  exit 0
fi

# Check whether a rebase is in progress.
is_rebasing() {
  [[ -d "$(git rev-parse --git-path rebase-merge)" ||
  -d "$(git rev-parse --git-path rebase-apply)" ]]
}

# Skip ongoing Git operations.
for state in \
  MERGE_HEAD \
  CHERRY_PICK_HEAD \
  REVERT_HEAD \
  rebase-merge \
  rebase-apply \
  sequencer; do
  if [[ -e "$(git rev-parse --git-path "$state")" ]]; then
    echo "Skipping synchronization: Git operation in progress."
    exit 0
  fi
done

# Synchronize only the configured branch.
if ! current_branch=$(git symbolic-ref --quiet --short HEAD); then
  echo "Skipping synchronization: detached HEAD."
  exit 0
fi

if [[ "$current_branch" != "$branch" ]]; then
  echo "Skipping synchronization: unexpected branch."
  exit 0
fi

# Stage all local changes.
git add -A

# Commit only when changes exist.
if git diff --cached --quiet; then
  echo "No local changes to commit."
else
  status=$?

  if [[ "$status" -ne 1 ]]; then
    exit "$status"
  fi

  git commit -m "snapshot: $(date '+%Y-%m-%d %H:%M:%S')"
fi

# Skip remote synchronization if new edits have appeared.
working_tree=$(git status --porcelain)

if [[ -n "$working_tree" ]]; then
  echo "Skipping remote synchronization: working tree changed."
  exit 0
fi

# Pull remote changes without automatically stashing local changes.
if git \
  -c rebase.updateRefs=false \
  -c rebase.autoSquash=false \
  pull --rebase --no-autostash --ff "$remote" "$branch"; then
  echo "Pull completed successfully."
else
  status=$?

  # Abort only a rebase started during this synchronization.
  if is_rebasing; then
    echo "Rebase failed. Aborting rebase." >&2
    git rebase --abort
  fi

  echo "Pull failed. Synchronization stopped." >&2
  exit "$status"
fi

# Push the synchronized branch without forcing remote updates.
git push --no-force --no-follow-tags \
  "$remote" "HEAD:refs/heads/$branch"

echo "Synchronization completed successfully."
