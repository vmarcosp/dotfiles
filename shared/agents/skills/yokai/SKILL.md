---
name: yokai
description: >-
  Prepare Yokai execution: create or repair repository-backed sensor checks, assess
  phase model tiers on board cards or in legacy YAML, or prepare sandbox images. Also
  hand one prompt to another coding agent with `yokai turn`, or steer a headless run.
  Use for /yokai, requests to improve checks or assign model tiers, when the user wants
  another agent (codex, opencode, ...) to do something, or when the user wants you to
  launch `yokai` unattended and handle its halts.
  Planning and running phases is the junji skill.
license: MIT
metadata:
  author: matheusps
  version: "1.0.0-alpha.14" # x-release-please-version
---

# Yokai — execution preparation, one-off turns and steering

Junji owns the method and Markdown scope. Yokai owns executable checks and runtime
choices. Read only the reference for the requested operation:

- **sensors**: [Sensor policy](references/sensors.md). Inspect real project checks,
  propose coverage and any justified removals, obtain permission to smoke-run
  temporary scripts, then review the results before saving. Keep failed product
  checks intact. Report missing coverage instead of inventing assertions.
- **assess**: [Phase assessment](references/assessment.md). Assess each unfinished
  phase. Save approved tier and reason under its card’s `yokai` object. Markdown runs retain the `phases` mapping in effort YAML. Preserve other settings and reviewed choices. Never write
  these choices into PLAN, phase-plan Markdown or backlog headings.
- **sandbox**: [Sandbox recipes](references/sandbox.md). Match the execution
  environment to the selected backend and the actual sensor prerequisites.
- **turn**: [One agent turn](references/turn.md). Hand one prompt to another coding
  agent, outside any run. Needs no prepared project.
- **steer**: [Steer a headless run](references/steer.md). Launch `yokai --json`, wait for
  it to exit, and act at each Halt by its code.

The rest of this file is about the three preparation operations.

These policy references are also bundled into the executable. `yokai setup` opens
the shared preparation wizard without an installed skill, as does the cockpit's Setup control.
It can save runtime preferences before a Junji plan exists. Bare `yokai` prepares missing inputs
and starts when ready; explicit setup waits for Start run or Save and exit.
`yokai guidance sensors|assess|sandbox|turn|steer` prints the corresponding policy without setup.

Show proposed changes before saving. A human-approved assessment saves `tier`
and `reason` directly; Yokai accepts that mapping without another approval
or fingerprints. Do not create `reviewed_sha256` fields. After command review and selected-environment smoke checks, save the complete
gate and shared version-2 `gate_review` metadata in `.koi/yokai.yml`, following the sensor
reference. Ask for Approve and test: approval to save is conditional on every check passing; any
failure needs explicit review. The wizard accepts unchanged skill-approved gates. Never fabricate approval or
create gate-review.yml. Setup never authorizes gated phases or overrides standing directives.
