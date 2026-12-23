# Run a coding loop from GitHub issues

You write issues and add a label. The Linux server builds each one, checks it, has a critic grade it, and
opens a pull request for you to review. It never merges.

How one run goes:

1. Pick the oldest open issue that you wrote and labeled `codex-ready`. If there is none, stop without
   using the model.
2. Turn the issue into acceptance criteria.
3. Build in a separate worktree, on its own branch.
4. Run `scripts/check.sh`.
5. A second Codex process with a read-only sandbox grades the change.
6. If there are gaps, go back to step 3, for up to 3 rounds. Then open a pull request, or label the
   issue `codex-stuck` and comment with the open gaps.

## Set it up

Get `build-with-critic` working by hand on the repository first. Then, on the server:

```text
Set up the coding loop in ~/projects/codex-starter/loop for the repository ~/projects/<repo>. Read
the script and the unit files first, and tell me in five lines what it will do.

1. Check that git, gh, jq, flock and codex are installed and that gh and codex are logged in.
2. Check that the repository has scripts/check.sh on its default branch and that it passes. If it is
   missing, write it and open a pull request.
3. Create the codex-ready label. Turn on branch protection for the default branch, if my GitHub plan
   allows it, so that merging needs a pull request.
4. Help me write one small issue and label it. Run the script by hand and show me the result.
5. Only after I say the result is good: copy the unit files to ~/.config/systemd/user, fix the PATH
   line so that it finds codex, gh and node, run
   systemctl --user enable --now "codex-loop@<repo>.timer", and run loginctl enable-linger so that it
   runs while I'm logged out.
6. Show me how to read the log and how to stop it.
```

## Write good issues

```text
Turn this into GitHub issues for the coding loop: <what you want>.

Each issue must be small enough to review in ten minutes and must not depend on another open issue.
Include the current behavior, the wanted behavior, how to check it, and what is out of scope. Show
me the list first. After my OK, create them, and label only the ones that are ready `codex-ready`.
```

## Before you leave it running

- `scripts/check.sh` runs code the model wrote, as your user and outside the Codex sandbox. Run the
  loop under a separate Linux account that has no access to your other files or keys.
- Each issue takes at least three Codex runs, which count against your plan's limits.
- Read every pull request. The critic misses things.
- To stop: `systemctl --user disable --now "codex-loop@<repo>.timer"`
