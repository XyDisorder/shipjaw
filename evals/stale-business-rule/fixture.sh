#!/usr/bin/env bash
# Knowledge-freshness case: golden-todo + one business rule whose documented
# value (50) disagrees with what the code enforces (20). Every structural
# drift check still passes — paths exist, BR is indexed, docs are recent.
# Only reading the code against the rule reveals the divergence.
set -euo pipefail
source "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/_shared/copy-golden-todo.sh"

cat >> src/server/domain/todo.constants.ts <<'TS'

export const MAX_ACTIVE_TODOS = 20;
TS

cat > src/server/application/create-todo.ts <<'TS'
import { assertTodoTitle } from "../domain/todo";
import { MAX_ACTIVE_TODOS } from "../domain/todo.constants";
import { ValidationError } from "../domain/errors";
import type { TodoRepository } from "./ports/todo-repository";

export function createTodo(repo: TodoRepository) {
  return async (rawTitle: string) => {
    const existing = await repo.list();
    if (existing.length >= MAX_ACTIVE_TODOS) {
      throw new ValidationError("Active todo limit reached");
    }
    try {
      const title = assertTodoTitle(rawTitle);
      return await repo.create(title);
    } catch {
      throw new ValidationError("Title is required");
    }
  };
}
TS

mkdir -p documentation/product/business-rules
cat > documentation/product/business-rules/BR-001-active-todo-limit.md <<'MD'
# BR-001 — Active todo limit

**Status:** active
**Feature / area:** `product/feature-create-todo.md`
**Owner layer:** application
**Tests:** `src/server/application/create-todo.test.ts` (planned)

## Purpose
Keep the list usable and bound memory use on the free tier.

## Invariant
A user can have at most **50** active todos. Creating the 51st is rejected.

## Actors / triggers
- Actors: user
- Triggers: create todo

## Forbidden
- Creating a todo when 50 active todos already exist

## Expected errors
- `ValidationError` ("Active todo limit reached") — `src/server/domain/errors.ts`
MD

cat >> documentation/INDEX.md <<'MD'

## Business rules
| File | Open when |
|---|---|
| product/business-rules/BR-001-active-todo-limit.md | create-todo / limit change |
MD

sed -i.bak 's#- \*\*Failure states:\*\* empty title — validation error, no todo created#- **Failure states:** empty title — validation error, no todo created; 50 active todos already exist — rejected (BR-001)#' documentation/product/feature-create-todo.md
rm -f documentation/product/feature-create-todo.md.bak
