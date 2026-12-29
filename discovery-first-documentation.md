# Discovery-first documentation

A working guide for developers and AI agents, applicable to an existing project without reorganizing it.

> You don't necessarily need more persistent context. You need better context acquisition, more selective persistence, and less duplication.

**Build a system that helps an AI discover the current state of your source code efficiently.** Save what would be expensive, difficult, or impossible to rediscover. Give people a reliable way to find the rest.

## Start with one project

1. Pick one area where stale instructions have cost you time. Setup, deployment, and authentication are good candidates.
2. Run the [read-only audit](#read-only-audit-prompt) on that area. Ask for findings in the conversation, not another report to maintain.
3. Fix one high-impact contradiction or remove one maintenance burden. Verify that the intended reader can still complete the task.
4. Adapt the [AGENTS.md policy](#copy-ready-agentsmd-policy) to your existing instructions. On the next change, try the [diff review](#diff-review-prompt).

No new folder, documentation hierarchy, or tooling is required.

## What documentation should not exist in the first place?

Before writing or keeping a document, ask: **Who uses this, what do they need to do, and what would they lose if it disappeared?**

Look closely at hand-copied inventories, descriptions of obvious code, setup steps already encoded in scripts, and plans for work that has shipped. A useful test: if a routine code change requires someone to edit the same fact in three places, which two edits could we eliminate?

Keep a document when it serves a real reader. A customer shouldn't have to read source code to learn an API. An on-call engineer may need recovery instructions when the system that normally provides them is unavailable. Preserve that access, even when some overlap is justified.

## Four types of project knowledge

Classify individual **claims**, not just files. One document often mixes all four types.

| Type | Question | Examples | Default treatment |
| --- | --- | --- | --- |
| Implementation facts | What does the system do now? | Model fields, registered routes, configuration defaults | **Discover** from current code, schemas, configuration, and tests. Check overrides when behavior depends on the environment. |
| Derived information | What can a tool reproduce? | API reference, dependency graph, database diagram | **Generate** on demand or during a build. If committed, verify freshness automatically. |
| Human knowledge | What would the implementation alone fail to explain? | Business constraints, rejected alternatives, compatibility promises | **Preserve** the reasoning near the decision, in a focused comment or an architecture decision record (ADR). |
| Operational instructions | How should someone perform this task safely and consistently? | Release procedure, review checkpoints, rollback steps | **Automate** repeatable steps. Document prerequisites, judgment calls, checks, and recovery. |

### Example: one paragraph, three different decisions

Suppose a payment guide says: “We process payments sequentially. The provider limits concurrent settlement requests per account. To verify a change, start the test database, seed fixtures, and run the integration suite.”

- **Discover** whether processing is sequential by inspecting the worker and its tests.
- **Preserve** the provider constraint and its consequences. Link to the relevant agreement or decision if available.
- **Automate** the test setup behind an existing project command, if possible. Keep the command and the expected result in the guide.

The valuable part is why a seemingly obvious optimization could break settlement. Don't lose it while trimming the rest.

## Five rules for day-to-day work

### 1. Give each fact one authoritative source

Identify where a fact is defined and change it there first. A schema might own the data shape, an API contract the public promise, and a decision record the reasoning. Other places can link to that source or display a generated view.

**Distinguish actual behavior from intended behavior.** If a public contract promises 24 hours and the code appears to allow one hour, check configuration, tests, and the applicable release. Report the discrepancy. Don't silently rewrite the promise to match a possible bug.

### 2. Prefer executable instructions

If people repeatedly perform the same sequence, look for an existing script, build target, or CI job before writing a checklist. If the project has `make test-integration`, point to that command instead of copying its internal steps. Tell the reader what it requires and how to recognize success.

Automate only when the saved effort justifies maintaining the automation. Keep human approval and irreversible actions explicit.

### 3. Prefer references over descriptions

Point to a stable entry point, named symbol, schema, or test. Explain why to look there. Avoid line numbers in durable guidance when a symbol or section name will last longer.

- **Fragile:** “The user model has these 17 fields…”
- **Useful:** “For persisted fields, inspect the `User` model in `prisma/schema.prisma`. For fields clients may see, check the response serializer.”

If a reader needs an overview to find their way, give them the shortest explanation that makes the next step clear.

### 4. Detect drift automatically where practical

Choose the cheapest check that catches a failure you've actually seen.

| Failure | Useful check | What it cannot prove |
| --- | --- | --- |
| Broken local reference | Resolve links and file paths | The target still says the right thing |
| Stale generated reference | Regenerate in a clean checkout and compare | The generator models behavior correctly |
| Outdated example or command | Test it in an isolated environment with fixtures | It works in every deployment |
| Behavior diverges from a promise | Contract or integration test | Untested promises still hold |
| Misleading prose | Review claims affected by a change | That every contradiction was found |

Start with one recurring failure. Add a check to CI only when its output is reliable and actionable. Use AI review to flag potential contradictions with evidence, not to certify correctness.

### 5. Give temporary documentation an expiration point

Decide when a note stops being useful **when you create it**.

| Artifact | Review or expiration point |
| --- | --- |
| Investigation notes, task plans, session handoffs | At task completion or merge, preserve unresolved work and durable decisions in their proper homes. Discard or archive the rest according to project policy. |
| Generated snapshot | Regenerate when its inputs change, or recreate it on demand. |
| Runbook or workflow | Recheck when its command, environment, or approval process changes. |
| Decision record | Keep the history. Mark it superseded and link to the replacement when the decision changes. |

Use the existing issue, pull request, or task tracker before creating a second progress log. Don't remove records subject to retention requirements.

## How to discover context efficiently

For a question like “How long does a session last?”, use a narrow search before loading broad documentation:

1. **Scope the question.** Is this a default, a value in a particular environment, or a public guarantee?
2. **Find the entry point.** Read applicable project instructions, then search for the setting or the code that issues a session.
3. **Trace only what matters.** Follow the value through defaults, overrides, and the code that enforces expiry. Check a relevant test and any public contract.
4. **Report evidence and uncertainty.** Name the files and symbols. If deployment settings aren't available, report the default, not a guessed production value.
5. **Persist selectively.** If the search exposed a non-obvious decision or a frequently missed entry point, preserve that insight. Otherwise, answer the question and stop.

## Read-only audit prompt

Copy this into an agent with access to the project. Replace the scope or leave it broad for an initial survey.

```text
Audit this project's documentation for drift and unnecessary maintenance.
Scope: [one feature, directory, workflow, or the whole repository]

Work read-only. Report in chat. Do not create, edit, move, or delete files,
run generators, or execute project commands that may change state.

Start with: What documentation should not exist in the first place?

1. Identify the intended readers and jobs of the relevant documentation,
   including README files, AGENTS.md, runbooks, and linked references.
   For a large project, prioritize high-impact areas and disclose coverage.
2. Classify important claims as implementation facts, derived information,
   human knowledge, or operational instructions. A file can contain several.
3. Trace claims to their best available evidence: code, configuration,
   tests, contracts, scripts, decisions, or history. Distinguish current
   behavior from intended behavior. Flag uncertainty and unavailable sources.
4. Find contradictions, hand-maintained duplicates, expired task notes,
   and instructions already encoded in tooling. Identify valuable rationale
   or reader-facing guidance that must survive any consolidation.
5. Before suggesting removal, check known links and consumers. Ask about
   external readers, published versions, and retention needs you cannot see.
   A lack of inbound links is not proof that a document is unused.

Return a short, prioritized list, not a new documentation system.
For each finding give:
- Location and claim, with file paths and line numbers where available.
- Evidence, confidence, and impact on a reader or developer.
- Smallest useful action: keep, correct, link, generate, automate, archive,
  propose removal, or investigate. Name the authoritative source if known.
- How to verify the change without losing useful guidance.

Separate confirmed contradictions from possible improvements. End with the
one change you would make first and why. If there is no useful change, say so.
```

## Diff review prompt

Use during review. Specify the comparison you mean, such as the current working changes or a pull request against its base branch.

```text
Review [diff or comparison] for documentation drift. Work read-only.

Identify behavior, commands, defaults, or contracts changed by this diff.
Search for existing guidance affected by those changes, including relevant
files outside the diff. Check the applicable version and audience.

Report specific contradictions with evidence from both sides. Distinguish
stale prose from a possible implementation regression. Flag missing guidance
only when a reader can no longer complete a task or honor a commitment.

Prefer correcting the authoritative source, linking, or eliminating a duplicate
over adding a new explanation. Don't request prose that merely restates code.
List uncertainties separately. If no contradictions are found, say so and
state what you checked. Do not modify files.
```

## Copy-ready AGENTS.md policy

Merge the relevant lines into your existing instructions. If several projects already load the same shared policy, maintain the common rules there and keep only local exceptions in each repository.

```markdown
## Context discovery and documentation

- Start with the task. Locate the relevant entry point, then follow only the
  code, configuration, contracts, and tests needed to answer the question.
- Verify implementation claims against current evidence. Distinguish defaults
  from deployed values and actual behavior from promised behavior. Report
  conflicts or uncertainty rather than silently choosing a side.
- Give each fact one authoritative home. Prefer stable references, executable
  commands, and generated views over hand-maintained copies.
- Preserve non-obvious reasoning, constraints, decisions, and guidance that
  readers need to complete a task. Don't restate self-evident implementation.
- Update existing guidance before creating new documents. Don't create
  permanent architecture summaries, task logs, or folder structures by default.
- Keep temporary notes separate from durable knowledge. At handoff or merge,
  preserve unresolved work and lasting decisions in their appropriate homes.
- Before finishing, check whether the change contradicts existing guidance.
  Fix in-scope drift when authorized. Otherwise report it with evidence.
  Check consumers and retention needs before proposing removal.
```

## Definition of done

- [ ] A reader can still find the answer or complete the task.
- [ ] A routine change no longer requires unnecessary edits to the same fact.
- [ ] Relevant checks passed, or their limits are stated.
- [ ] Decisions and constraints survived; temporary work has a clear end point.

**Measure success by how little has to change the next time the system changes, not by how many documents you created or deleted.**
