---
name: research
description: Investigate a question with primary sources, compare prior art or run a reproducible benchmark. Use for /research, source checks, technical comparisons and evidence for a decision.
---

# Research

Choose the requested depth or state your choice based on the decision.

| Depth | Scope | Stop when |
| --- | --- | --- |
| quick | One bounded question | A primary source or direct probe answers it, or you identify the missing evidence. |
| standard | Default for a choice | Compare the viable options on the same criteria and check the strongest counterexample. |
| deep | Large, contested or expensive decisions | Independent investigations converge or you explain the remaining disagreement and its impact. |

1. State the question, target version, constraints and what result would change the decision.
   For deep or large investigations, assign separate questions or competing hypotheses to independent
   subagents. Follow `~/.agents/rules/models.md` when present, otherwise use the host's delegation rules.
   Give agents the question and constraints before sharing conclusions. If delegation is unavailable,
   disclose the missing independent check.
2. Inspect original specifications, maintainers' docs, releases, source or measured behavior.
   For SDK/API references follow `~/.agents/rules/context7.md` when present. Otherwise start with
   the official documentation. Open the underlying source and verify
   the exact passage and version. Use search summaries only to locate originals.
3. Apply the relevant methods below. Recheck conflicting claims against the target environment.
4. Give the answer first. Attach a direct link and section, or repository revision and file/lines,
   to each material fact. Cite measurements by run and raw output. Label hypotheses with a
   falsifying test. Separate recommendations from observations. Report gaps and what remains
   undecidable if a source, run or comparison is missing.

## Prior art

Include the current approach. Find existing implementations and compare them against the same
use case, constraints, maintenance cost and failure modes. Cite each alternative. Identify what
can be reused and the concrete gap that remains. Bound absence claims by where you looked.

## Benchmark

Define a baseline, representative input, metric with units, and success criterion before running.
Record hardware, OS, versions, revisions, data or seed, settings and exact setup and run commands.
Check equivalent outputs first. Keep conditions fixed, disclose warm-up and cache policy, alternate
variants and repeat. Save raw samples, counts, median and spread per variant, delta from baseline,
failures, noise and limits to generalization. Label unexecuted plans and estimates explicitly.
