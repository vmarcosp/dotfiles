---
name: review
description: Review a diff or PR for defects and regressions. Use for code review or when Forge needs a reviewer without a project-specific skill.
license: MIT
metadata:
  author: Marcos Oliveira
  version: "3.0.0"
---

# Review

1. **Set the scope.** Identify the intended behavior from the request, issue or PR. State any assumptions if intent is unclear. Use the caller's range, otherwise compare the PR head to its merge base. For local work, include staged, unstaged and relevant new files. Read every changed file and follow affected callers.
2. **Check behavior.** Trace normal, boundary and failure cases. Look for bugs, regressions and missed requirements. Check permissions, input handling and sensitive data where the change crosses a trust boundary. Compare against applicable API contracts, design decisions and ADRs.
3. **Check tests.** Verify that assertions catch the failure and existing checks still protect the behavior. Run relevant checks within the caller's scope. Separate observed failures from risks inferred from code.
4. **Report.** Give the verdict first. Request changes for blockers, approve when only advisory findings remain or no issues surfaced, or mark the review incomplete if missing evidence prevents a decision. List findings by severity (blocker, should-fix, nit). Give each a `file:line`, triggering case, impact and concrete fix or regression test. Skip personal preferences. Include the reviewed range, checks run, results and gaps.

Return the report to the caller. Follow its reporting format and severity scale when supplied. Leave fixes to the implementer. Post externally only when authorized.
