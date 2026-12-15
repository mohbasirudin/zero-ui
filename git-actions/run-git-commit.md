\# Run Git Add and Commit

Follow these instructions to stage all changes and commit them with a commit message generated from the added, modified, or deleted files.

\## Instructions

1\. **Check working tree status**

   \- Run `git status` to inspect all untracked, modified, renamed, and deleted files.

   \- If there are no changes to commit, inform the user and stop.

2\. **Stage changes**

   \- Run `git add -A` (or `git add .`) to stage all changes.

3\. **Inspect staged changes**

   \- Run `git diff --cached --stat` (and `git diff --cached` when needed) to review the files and actual changes being committed.

4\. **Generate the commit message**

   \- Write a clear, concise commit message based directly on the files that were added, modified, or deleted and the purpose of the changes.

   \- Follow Conventional Commits style (`feat(scope): ...`, `fix(scope): ...`, `refactor(scope): ...`, `docs(scope): ...`, `test(scope): ...`, `chore(scope): ...`).

   \- Do **not** copy the previous commit message or use generic placeholders such as `"Auto-generated commit"` or `"update files"`.

   \- Do **not** add any AI attribution or co-author trailers (e.g. `Co-Authored-By: Claude ...`, `Generated with Claude Code`). The commit author is the repository's configured git user only.

5\. **Create the commit**

   \- Run `git commit -m "<generated commit message>"`.

   \- Do not run `git push` unless the user explicitly asks to push.

6\. **Report the result**

   \- Show the commit hash, the generated commit message, and a brief summary of the committed files.

