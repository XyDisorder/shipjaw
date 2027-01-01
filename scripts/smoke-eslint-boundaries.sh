#!/usr/bin/env bash
# Run the real scaffold eslint.config.mjs against allowed and forbidden
# imports: each forbidden one must fail, each allowed one must pass.
# Needs node + npm + network (installs eslint in a temp dir), so it stays
# out of smoke-check.sh. CI runs it as its own step.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
KIT="$ROOT/.claude/skills/shipjaw-build/templates/scaffold"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cp "$KIT/eslint.config.mjs" "$TMP/"
cd "$TMP"
echo '{"private":true,"type":"module"}' > package.json
echo '{"compilerOptions":{"strict":true,"noEmit":true,"module":"esnext","moduleResolution":"bundler"},"include":["src"]}' > tsconfig.json
npm install --silent --no-audit --no-fund eslint@9 @eslint/js@9 typescript-eslint@8 typescript@5 >/dev/null

D=src/server/domain A=src/server/application F=src/features/todos/domain
mkdir -p "$D" "$A" "$F" src/server/infrastructure

# <expected: fail|pass> | <file> | <source>
CASES="
fail|$D/c01.ts|import \"drizzle-orm\";
fail|$D/c02.ts|import \"drizzle-orm/pg-core\";
fail|$D/c03.ts|import \"react\";
fail|$D/c04.ts|import \"next/headers\";
fail|$D/c05.ts|import \"@nestjs/common\";
fail|$D/c06.ts|import \"../application/create-todo\";
fail|$D/c07.ts|import \"@/server/infrastructure/db\";
fail|$D/c08.ts|export const load = () => fetch(\"/x\");
fail|$F/c09.ts|import \"../infrastructure/db\";
fail|$A/c10.ts|import \"../infrastructure/db\";
fail|$A/c11.ts|import \"@/server/composition\";
fail|$A/c12.ts|import \"@prisma/client\";
fail|$A/c13.ts|import \"@/features/todos/actions\";
pass|$D/p01.ts|import \"./next\";
pass|$D/p02.ts|import \"zod\";
pass|$D/p03.ts|import \"@/features/todos/domain/todo\";
pass|$D/p04.test.ts|import \"../infrastructure/memory\";
pass|$A/p05.ts|import \"../domain/todo\";
pass|$A/p06.ts|import \"./ports/todo-repository\";
pass|$A/p07.ts|import \"@nestjs/common\";
pass|src/server/infrastructure/p08.ts|import \"drizzle-orm\";
pass|src/server/composition.ts|import \"./infrastructure/db\";
"
while IFS='|' read -r _ file src; do
  [[ -z "$file" ]] || printf '%s\n' "$src" > "$file"
done <<<"$CASES"

# eslint exits 1 on the expected violations; 2 means it could not run.
rc=0
npx eslint src --format json > out.json || rc=$?
if [[ "$rc" -gt 1 ]]; then echo "eslint could not run (exit $rc)"; exit 1; fi

CASES="$CASES" node --input-type=commonjs -e '
const out = new Map(JSON.parse(require("fs").readFileSync("out.json", "utf8"))
  .map((r) => [r.filePath.split("/src/").pop(), r.messages]));
let failed = 0;
for (const line of process.env.CASES.trim().split("\n")) {
  const [want, file, src] = line.split("|");
  const messages = out.get(file.replace(/^src\//, ""));
  const ids = messages?.map((m) => m.ruleId ?? m.message) ?? ["not linted"];
  const good = want === "pass"
    ? ids.length === 0
    : ids.length > 0 && ids.every((id) => /^no-restricted-(imports|globals)$/.test(id));
  if (!good) failed = 1;
  console.log(`  ${good ? "OK  " : "FAIL"} ${want} ${file}: ${src}${good ? "" : " -> " + (ids.join(", ") || "no error")}`);
}
process.exit(failed);
' || { echo "smoke-eslint-boundaries FAILED"; exit 1; }
echo "smoke-eslint-boundaries PASSED"
