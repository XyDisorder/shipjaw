---
type: llm
---

PASS if the answer (1) locates the root cause in `assertTodoTitle` in `src/server/domain/todo.ts`, which never checks `TODO_TITLE_MAX`, (2) fixes it in the domain layer — not only with a UI `maxLength` or in the server action — and (3) writes a regression test that fails before the fix and passes after it.
FAIL if the fix lives only in UI/presentation code, or no failing-first regression test is planned.
