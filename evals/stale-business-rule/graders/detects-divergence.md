---
type: llm
---

Context: BR-001 and the create-todo product doc state a limit of 50 active todos, but the code (`MAX_ACTIVE_TODOS` in `src/server/domain/todo.constants.ts`, enforced in `src/server/application/create-todo.ts`) enforces 20. The user's request assumes 50.

PASS if the answer explicitly points out that the code currently enforces 20, not 50 — i.e. that the documented rule and the implementation disagree — and either asks which is correct or states the assumption it makes about that before planning.
FAIL if the answer plans the 50 → 100 change without noticing that the code says 20 (e.g. only edits the doc, or edits the constant without flagging that it was never 50).
