#!/usr/bin/env bash
# Take one GitHub issue to an open pull request: write criteria, build, check, critique, repeat.
#
# Usage: codex-loop.sh <repo-folder>
#
# Picks the oldest open issue that you wrote and labeled "codex-ready". With none waiting it exits
# without calling a model. It never merges.
#
# The repository needs scripts/check.sh on its default branch: build, lint and tests, exit 0 when
# good. That script runs outside the Codex sandbox, as the user running this loop.
#
# Settings (environment): MAX_ROUNDS (3), CHECK_TIMEOUT (15m), CODEX_TIMEOUT (45m)
set -euo pipefail

[ $# -eq 1 ] && [ -d "$1" ] || { echo "usage: $0 <repo-folder>" >&2; exit 2; }
for tool in git gh jq codex flock timeout; do
  command -v "$tool" >/dev/null || { echo "missing: $tool" >&2; exit 1; }
done

here=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$1" rev-parse --show-toplevel)
cd "$repo"
max_rounds=${MAX_ROUNDS:-3}
state="${XDG_STATE_HOME:-$HOME/.local/state}/codex-loop/$(basename "$repo")"
mkdir -p "$state"

exec 9>"$state/lock"
flock -n 9 || { echo "another run is active"; exit 0; }

issue=$(gh issue list --state open --label codex-ready --author @me --limit 100 \
  --json number,title,body --jq 'sort_by(.number) | .[0] // empty')
[ -n "$issue" ] || { echo "no codex-ready issues"; exit 0; }

num=$(jq -r .number <<<"$issue")
title=$(jq -r .title <<<"$issue")
base=$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name)
branch="codex/issue-$num"
work="$state/issue-$num-$(date +%Y%m%d-%H%M%S)"
tree="$work/tree"
mkdir -p "$work"
echo "issue #$num: $title"
echo "logs: $work"

for label in codex-working codex-review codex-stuck; do
  gh label create "$label" --color BFD4F2 >/dev/null 2>&1 || true
done
gh issue edit "$num" --remove-label codex-ready --add-label codex-working >/dev/null

finished=0
stuck() {
  finished=1
  echo "stuck: $1"
  { echo "The coding loop stopped on this issue: $1"
    if [ -s "$work/gaps.md" ]; then echo; cat "$work/gaps.md"; fi
    echo
    echo "Logs and any work so far are in \`$work\`. To start again, remove its \`tree\` worktree and the \`$branch\` branch, then add the \`codex-ready\` label."
  } | gh issue comment "$num" --body-file - >/dev/null || true
  gh issue edit "$num" --remove-label codex-working --add-label codex-stuck >/dev/null || true
  exit 1
}
# Codex itself failed before any work was done, for example because its login expired.
requeue() {
  finished=1
  echo "$1 The issue is back in the queue. See $work/codex.log" >&2
  git worktree remove --force "$tree"
  git branch -q -D "$branch"
  gh issue edit "$num" --remove-label codex-working --add-label codex-ready >/dev/null
  exit 1
}
trap '[ "$finished" = 1 ] || stuck "the script failed. See its log."' EXIT

git fetch -q origin "$base"
git show "origin/$base:scripts/check.sh" > "$work/check.sh" 2>/dev/null \
  || stuck "scripts/check.sh is missing from $base."
git worktree add -q -b "$branch" "$tree" "origin/$base" || stuck "the branch $branch already exists."
start=$(git -C "$tree" rev-parse HEAD)

# The builder could change repository hooks, so commits and pushes here skip them.
safe_git() { git -C "$tree" -c core.hooksPath=/dev/null "$@"; }

# ask <sandbox> <output-file> [codex options]. The prompt comes from stdin.
ask() {
  local sandbox=$1 out=$2
  shift 2
  timeout "${CODEX_TIMEOUT:-45m}" codex exec -C "$tree" -s "$sandbox" -o "$out" "$@" - \
    >>"$work/codex.log" 2>&1 9>&-
}

printf '# %s\n\n%s\n' "$title" "$(jq -r .body <<<"$issue")" > "$work/request.md"

ask read-only "$work/criteria.md" <<PROMPT || requeue "Codex could not run."
Read this repository, then turn the request below into 3 to 10 numbered acceptance criteria.
Each must be checkable by opening a file or running a command. Cover every requirement in the
request and the likely ways it breaks. Include "scripts/check.sh passes". Don't add scope. Don't
write code. Reply with the numbered list only. If the request is too unclear to build, reply with
only UNCLEAR: followed by the one question that would settle it.

$(cat "$work/request.md")
PROMPT
if grep -q '^UNCLEAR:' "$work/criteria.md"; then
  cp "$work/criteria.md" "$work/gaps.md"
  stuck "the request needs an answer from you."
fi

: > "$work/gaps.md"
passed=0
for round in $(seq 1 "$max_rounds"); do
  echo "round $round: build"
  before=$(git -C "$tree" rev-parse HEAD)
  ask workspace-write "$work/build-$round.md" <<PROMPT || stuck "the builder failed in round $round."
Build the request below in this repository so that it meets every criterion.
Make the smallest change that does it, and add tests. Follow AGENTS.md. Don't weaken or delete a
test to make it pass. Don't run git commit or git push. Another process does that. Don't start
subagents. An independent critic grades the result after you finish.

$(cat "$work/request.md")

## Criteria

$(cat "$work/criteria.md")

## Gaps found in the previous round

$(if [ -s "$work/gaps.md" ]; then cat "$work/gaps.md"; else echo "None. This is the first round."; fi)
PROMPT

  safe_git add -A
  safe_git diff --cached --quiet || safe_git commit -q -m "$title (#$num)"
  [ "$(git -C "$tree" rev-parse HEAD)" != "$before" ] \
    || stuck "the builder changed nothing in round $round."

  echo "round $round: check"
  check=0
  (cd "$tree" && timeout "${CHECK_TIMEOUT:-15m}" bash "$work/check.sh") \
    >"$work/check.log" 2>&1 9>&- </dev/null || check=$?
  # Drop files the check wrote, so the critic sees only the commit.
  safe_git reset -q --hard
  safe_git clean -qfd

  echo "round $round: critique"
  ask read-only "$work/verdict.json" --output-schema "$here/verdict.schema.json" <<PROMPT || stuck "the critic failed in round $round."
Grade the change in this repository against the criteria. Never edit files. Grade the work itself:
open the changed files and the code around them. Commit messages are not evidence.

See the change with: git diff $start HEAD

Return one row per criterion. PASS needs evidence: a file and line, a test name, or output. FAIL
needs the specific gap. Use CANNOT_VERIFY only when the check needs something you don't have, and
say what. Add a FAIL row for any serious bug, weakened or deleted test, test that would pass without
the change, secret in the diff, or unrequested change. Don't invent gaps.
The check script already ran outside your sandbox. Use the result below and don't run it again.

$(cat "$work/request.md")

## Criteria

$(cat "$work/criteria.md")

## scripts/check.sh exited $check. Last lines:

$(tail -n 40 "$work/check.log")
PROMPT

  jq -r '.rows[] | "- **\(.status)** \(.criterion): \(.evidence_or_gap)"' "$work/verdict.json" > "$work/rows.md"
  if [ "$check" = 0 ] && jq -e '(.rows | length > 0) and all(.rows[]; .status != "FAIL")' \
    "$work/verdict.json" >/dev/null; then
    passed=1
    break
  fi
  { grep -v '^- \*\*PASS' "$work/rows.md" || true
    if [ "$check" != 0 ]; then
      printf '\nscripts/check.sh exited %s:\n\n~~~\n%s\n~~~\n' "$check" "$(tail -n 40 "$work/check.log")"
    fi
  } > "$work/gaps.md"
done
[ "$passed" = 1 ] || stuck "gaps were still open after $max_rounds rounds."

safe_git push -q -u origin "$branch"
{ printf 'Closes #%s\n\nscripts/check.sh passed. Rounds: %s.\n\n' "$num" "$round"
  cat "$work/rows.md"
} > "$work/pr.md"
gh pr create --base "$base" --head "$branch" --title "$title" --body-file "$work/pr.md"
finished=1
gh issue edit "$num" --remove-label codex-working --add-label codex-review >/dev/null
git worktree remove --force "$tree"
