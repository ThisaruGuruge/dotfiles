# Follow-up review

A quick pass over my open threads and what changed since my last review. It is not a fresh review of the whole PR.

## Collect

- Through GraphQL `pullRequest.reviewThreads` (paginate): each unresolved thread **that I started**, with its replies, path and outdated state. Other reviewers' threads are theirs: leave them alone.
- Points I made in review bodies or conversation comments that are still open.
- The changes since the commit of my latest review (its `commit_id`) up to the current head, leaving out what merely came in from the base branch. If a force-push removed that commit, tell me, and compare against the current diff for the files in my threads.
- The latest coverage report. Apply the coverage rule in `SKILL.md`.

## Judge

For each of my open points, read the current code, not just the reply or the outdated flag:

| Status | Meaning | Action after approval |
| --- | --- | --- |
| **Fixed** | The code resolves it, here and in the "other places" I asked about | 👍, then resolve |
| **Partly fixed** or **Not fixed** | Something is still missing | Reply saying what's missing; leave open |
| **Needs me** | The author disagrees, asks a question, or defers it | I decide the reply |

The 👍 goes on the author's latest reply in the thread, or on my original comment if they didn't reply.

Then check the new changes for problems they introduce, using "What to flag" and the verify step in `SKILL.md`, in a single pass. Include a serious problem you notice elsewhere, marked as missed last time.

## Report

Show one batch: a short summary with CI status, coverage and what you couldn't check; every open point with its status, the evidence (`file:line`), and the draft reply if any; then new draft comments by level; then anything unsure, the review body and the suggested verdict. Write replies and comments by following [voice.md](voice.md). Wait for my approval of the batch.

## Apply

First do the checks in steps 1 and 2 of [posting.md](posting.md). Then:

- React with `addReaction` (`content: THUMBS_UP`), then resolve with `resolveReviewThread`.
- Reply with `addPullRequestReviewThreadReply`.
- Post new comments and the verdict as one review (steps 3 and 4 of `posting.md`). Points outside a thread get their answer in that review's body.

Read the threads back and report what was resolved, what was replied to, and anything that failed.
