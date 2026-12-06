---
name: incremental-commits
description: "Use when splitting work into reviewable commits."
---

# Incremental Commits

Break this work into incremental commits stacked on top of each other. Avoid both tiny commits and one mega-commit. Each commit should deliver a coherent, reviewable increment with its relevant tests and leave the project working. Inspect the diff and dependencies before choosing boundaries. Preserve unrelated work, and do not rewrite published history or push without approval.