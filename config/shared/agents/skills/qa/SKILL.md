---
name: qa
description: QA a change against acceptance criteria. Use for bug reproduction, before/after verification or the QA stage of another workflow.
---

# QA

Project QA skills extend these steps with their fixtures, commands and checks. Read the applicable skill first and run one combined pass. For example, in the Scena repository, use `scena-qa` and follow `scena-video` for recordings.

1. **Define acceptance.** Turn each requirement into an action and an observable expected result. Include relevant failure paths and adjacent behavior at risk. Identify the base and candidate revisions.
2. **Preflight.** Verify the build under test, dependencies, services, test accounts, permissions and any usage budget. Use an isolated environment, disposable data and a fresh browser profile for UI work. Keep secrets and personal data out of evidence. Record missing prerequisites and continue independent checks.
3. **Exercise the change.** For a fix, reproduce the failure on the base. Repeat the same steps with equivalent inputs on the candidate. For a feature, compare with the prior behavior where applicable. Record unavailable baselines. Run relevant automated checks and exercise the real interface or command. Compare actual outcomes with each expected result.
4. **Collect evidence once.** Keep commands and output for nonvisual checks. For UI, cover relevant viewports. Record each distinct flow and viewport with the project's recorder or follow `EVIDENCE.md` in the installed `demo` skill. Reuse the same recordings for QA and proof of work. If recording is unavailable or fails, retain screenshots or logs and state the limitation. Label each result with the scenario, tested SHA, viewport when applicable and evidence path or link. Identify uncommitted changes separately. Verify that evidence opens and shows the outcome. For video, build the review page below once across the final recordings.
5. **Report.** For each criterion give PASS, FAIL or BLOCKED, expected and actual behavior, reproduction steps and evidence. Include the environment, commands, results and how to unblock missing checks. Any failure makes the overall result FAIL. Otherwise, unresolved required checks make it BLOCKED. PASS requires all required checks to pass. Clean up test resources and return the report to the caller. After a fix, rerun affected checks and update the evidence.

## Review page

Load the installed `scena` skill and follow the applicable artifact and delivery rules.
If Scena is unavailable, return verified local clips and report the missing review page.
Mark required delivery checks BLOCKED. Group clips and related artifacts
on one responsive page by flow, viewport, tested SHA and result. Verify playback, controls,
seeking and `playsinline` on the served page. For a requested Tailnet delivery or when clips exceed the embed limit, use a private read-only page,
serve adjacent MP4s with byte-range support, and verify MagicDNS and Tailscale IP links. Return the verified link
or the access blocker. Keep PR evidence accessible independently of private links.
