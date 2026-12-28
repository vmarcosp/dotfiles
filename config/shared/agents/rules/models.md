# Model tiers

Resolve each tier to a model and effort for the current agent environment:

| Tier | Claude Code | Codex | Typical work |
|---|---|---|---|
| `low` | Sonnet 5.6 + `high` | GPT-6.2 Sol + `medium` | Mechanical implementation, fixes, simple QA |
| `medium` | Opus 5.6 + `medium` | GPT-6.3 Astra + `medium` | Planning, implementation with judgment, small reviews |
| `high` | Opus 5.6 + `high` | GPT-6.3 Astra + `high` | Large reviews, difficult decisions, complex RFCs |

Use the current environment's available model identifier and configure the listed effort when the
agent tool supports it. Report the selected model and effort. If either is unavailable, report the
limitation and choose the closest available pair; do not silently substitute. `session` means the
current session, with its existing model and effort.

When delegating, prefer the current harness's subagent capability if it supports the required
model, effort, isolation and session lifetime. Otherwise, select an installed backend that can
satisfy those requirements and resolve the tier against that backend's column. If the backend
has no column, use its available models and efforts to match the tier's typical work, and
report the chosen mapping. Do not pass another provider's model identifier to it.

For independent headless turns, use the selected backend's CLI or `yokai turn` with explicit
model and effort. For multi-turn work, retain the agent/session identifier when the harness
supports resumption; otherwise transfer the task state to a fresh turn.

Marcos's explicit choice wins over role overrides, skill presets and these defaults, in that order.
A model override should include effort; if omitted, use the role's tier effort where supported.
Independent reviewers use separate agents. For a council, prefer distinct models when available;
report when both opinions use the same model.

| Work | Default tier |
|---|---|
| Implement or fix, mechanical | `low` |
| Implement with judgment, small review, live QA | `medium` |
| Large review, run review, complex RFC | `high` |
| Junji begin/plan/refine | `medium`, one named agent kept alive |
| Outside opinion | `/deliberate` level chooses the tier |

The `/forge` presets and role overrides choose tiers for its PR loop.
