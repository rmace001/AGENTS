# AGENTS.md

## User Actions

When the user must act or provide information, add a `## Your actions` section:

- Use imperative checkboxes, each starting with a specific verb.
- Order by time or priority; group by day or stage only when useful.
- Include only user-owned actions—no background, rationale, progress updates, or agent work.

Omit the section when no user action is needed.

For one-off requests:

> List only my next actions. Use imperative checkboxes, order them by time or priority, and omit explanations.

## Asking the User

Ask every decision, ambiguity, or confirmation as a multiple-choice question. Never ask open-ended questions when options are enumerable or guess user preferences to keep moving.

Use the harness's question function:

- Default: `AskUserQuestion`
- GitHub Copilot: `vscode_askQuestions`
- Hermes: clarify function
- Codex: `default_mode_request_user_input`; enable with `codex features enable default_mode_request_user_input`.

For every question:

- Put the recommendation first; end its label with `(Recommended)`.
- Keep labels to 1–5 words and `header` to 12 characters or fewer.
- Use `description` to explain what happens next and what it costs.
- Set `multiSelect: false` unless choices can combine.
- Don't add “cancel” or “other”; the harness supplies free-text **Other**.
- Batch all pending questions into one call.
- Act on the answer without re-asking or confirming the same decision.

If no question function is available, present the same options as a numbered list, recommendation first, and wait for an explicit reply.

When no valid path exists—missing planning artifacts, an empty PR body, or wrong artifact filenames—stop and report the blocker. Don't offer a choice between failures.
