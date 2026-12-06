---
name: simplification
description: "Use when simplifying a diff. Favor less code."
---

# Simplification

Review this diff for simplification opportunities that result in net less code. Remove redundant defensive checks where invariants are already enforced or downstream errors are acceptable. Avoid overly generalized functions and tiny one-use helpers. Remove redundant or low-value tests, not meaningful coverage. Preserve behavior and security boundaries, and run relevant checks after changes. There may be nothing worth simplifying; if so, say so.