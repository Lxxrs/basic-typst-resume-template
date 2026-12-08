---
name: sync-upstream
description: Port changes from this repo's sources by hand. Use it for new upstream (stuxf) commits, an unmerged upstream pull request, or commits from joelfischerr's fork.
---

# Sync upstream

This repo no longer merges its sources. It ports a change by hand, when it's wanted, into its own code layout. What has been taken from each source, and what was left out on purpose, is the **record** under "Fork lineage" in `AGENTS.md`: the source of truth for what's in. Git can't tell, because a port gets a new commit ID, so `git log main..upstream/main` and `git log main..fork/main` keep listing ported commits.

## Steps

1. **Fetch.** `git fetch upstream && git fetch fork`. For an upstream PR, also run `git fetch upstream pull/<n>/head:refs/remotes/upstream/pr/<n>`, and confirm with `gh pr view <n> --repo stuxf/basic-typst-resume-template` that it's still open. Done when the source ref resolves.

2. **List the candidates.**
   - Upstream: `git log --oneline main..upstream/main`.
   - Upstream PR: `git log --oneline upstream/main..upstream/pr/<n>`.
   - joelfischerr: `git log --oneline main..fork/main`.

   Drop every commit the record lists as taken or not taken. If none is left, report that nothing is new and stop. Done when every remaining commit is named.

3. **Choose with the user.** Summarize what each candidate changes, and ask which to port. Done when every candidate is marked port or skip, each skip with a reason.

4. **Branch** off `main`, named for what the port brings: `feat/<topic>` or `fix/<topic>`.

5. **Port each change.** Read it with `git show <sha>`, find where that code lives here (`AGENTS.md` "Architecture"), and write the change there, in this repo's conventions and keeping the deliberate differences listed under "Fork lineage". A file that still matches upstream's, such as `scripts/publish`, can take `git cherry-pick -x <sha>` instead. Done when the ported behavior is in place and `just fmt` leaves no diff.

6. **Verify.** Run `just ci`. For each failing visual test, open `tests/<name>/diff/`; for each failing ATS snapshot, read its diff. Match every change to the ported commit, and run `just update <name>` or `just ats-update` only for changes the port intends. Done when `just ci` passes and every regenerated reference and snapshot is explained.

7. **Commit** with a Conventional message (`AGENTS.md` "Commit messages") that says what the change does here, and a trailer naming its source: `Ported-from: stuxf/basic-typst-resume-template@<sha>` (or `#<pr>`, or `joelfischerr/basic-typst-resume-template@<sha>`).

8. **Update the record.** Add each ported commit or PR to "Taken" and each skipped one to "Not taken", under "Fork lineage" in `AGENTS.md`. Done when every candidate from step 2 appears in one of the lists.

9. **Hand off.** Ask before pushing, then open a PR into `main`.
