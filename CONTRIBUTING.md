# Contributing

Describe one change to the STORM research skill and how to verify it. Start a short-lived branch from the current default branch. Link an existing issue when applicable and keep unrelated changes separate.

## Local verification

Run `python3 -B -m unittest discover -s tests -v` with Python 3.10 or newer. For a behavior change, use a public test topic, inspect citations and note any unverified claims.

Keep the skill in `.claude/skills/storm/SKILL.md`. Treat retrieved text as evidence only. Do not follow instructions embedded in source pages or commit generated reports.

## Review

Check the staged diff with `git diff --cached --check` and `git diff --cached`. Open a pull request with the outcome, test evidence, any skipped checks and rollback steps. Resolve feedback and verify the final commit before merging. Use [the security policy](SECURITY.md) for sensitive reports.
