# Posting an approved batch

Post only what I approved, with the verdict I chose.

1. **Recheck the head SHA.** If it moved since you reviewed, stop, tell me what changed, and get approval again.
2. **Check for a pending review of mine** on the PR. If there is one, ask me what to do with it before writing anything: GitHub allows one at a time, and thread replies can get swept into it.
3. **Post one review** with `gh api repos/{owner}/{repo}/pulls/{number}/reviews --input <file>`, where the JSON file holds:
   - `commit_id`: the reviewed head SHA
   - `event`: `APPROVE`, `COMMENT` or `REQUEST_CHANGES`
   - `body`: required for `COMMENT` and `REQUEST_CHANGES`; `LGTM` for a clean approval
   - `comments`: each with `path`, `line`, `side` (`RIGHT`, or `LEFT` for a deleted line) and `body`, plus `start_line` and `start_side` for a range

   Inline comments can only anchor to lines in the diff; anchors were checked before I approved. If one is rejected, show me the new placement before posting.
4. **Verify:** read the review back and give me its URL and comment count. After a failed or unclear request, check what landed before retrying, so nothing is posted twice.
