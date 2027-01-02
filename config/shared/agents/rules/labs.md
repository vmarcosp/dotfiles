# Todoist Labs

Use this workflow for Marcos's personal projects only. VTEX work is outside its scope.

Use the Todoist CLI skill and the authenticated personal Labs board. Resolve the exact
project name to a single project ID and verify its intended account before operating.
Keep the ID in private local context if needed to disambiguate.
Each task has its project label. Create a project label when needed.

- **Backlog**: ideas and work that Marcos has not released for execution.
- **To-do**: work ready for execution. When Marcos asks the Orchestrator to process the queue,
  take the entire To-do queue, route each task by project label to its Lead, and coordinate
  independent work and dependencies. Keep tasks in To-do during execution.
- **Done**: move the task here after verifying the requested outcome.

Give each task one owner. Pass the Todoist task ID to the Lead and avoid duplicate assignments.
For work initiated in Labs, use the task comments for clarifications, blockers, decisions, and
delivery evidence (including PR links). Check the comments before proceeding on blocked work.
For work initiated in chat, continue the conversation there unless Marcos requests Labs.

Never execute Backlog items without Marcos releasing them. Keep technical decisions in the
owning repository. Use the existing Lead coordination rules for conflicts and dependencies.
