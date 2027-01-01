// Copy to eslint.config.mjs. Requires:
// eslint, @eslint/js, typescript-eslint, eslint-config-next (or equivalent)
import eslint from "@eslint/js";
import tseslint from "typescript-eslint";

// Dependency rule (project-structure.md): presentation → application → domain,
// infrastructure → application's ports. Matches `domain/` and `application/`
// folders at any depth (src/server/domain, src/features/x/domain, …).
// zod is allowed on purpose; Nest decorators are only barred from domain.
// Not caught: dynamic `import()`. If you add another `no-restricted-imports`
// block for the same files, merge it here — the last one replaces the others.
const TEST_FILES = ["**/*.{test,spec}.{ts,tsx}", "**/__tests__/**"];
const FRAMEWORK_PACKAGES = ["react", "react-dom", "next", "drizzle-orm", "@prisma/client"];
const FRAMEWORK_SUBPATHS = ["react/*", "react-dom/*", "next/*", "drizzle-orm/*", "@prisma/*", "@supabase/*"];
const OUTER_LAYERS = [
  "**/infrastructure/**",
  "**/presentation/**",
  "**/composition",
  "**/composition/**",
  "**/components/**",
  "**/features/*/actions",
  "@/app/**",
];

const boundary = (message, { packages = [], groups = [] } = {}) => [
  "error",
  {
    paths: [...FRAMEWORK_PACKAGES, ...packages].map((name) => ({ name, message })),
    patterns: [{ group: [...FRAMEWORK_SUBPATHS, ...OUTER_LAYERS, ...groups], message }],
  },
];

export default tseslint.config(
  eslint.configs.recommended,
  ...tseslint.configs.recommendedTypeChecked,
  {
    languageOptions: {
      parserOptions: {
        projectService: {
          // This file itself (and any plain-JS config like postcss.config.mjs)
          // isn't in tsconfig's `include` — let type-checked rules lint it
          // without a real project instead of erroring on every run.
          allowDefaultProject: ["eslint.config.mjs"],
        },
        tsconfigRootDir: import.meta.dirname,
      },
    },
    rules: {
      "@typescript-eslint/no-explicit-any": "error",
      "@typescript-eslint/no-unsafe-assignment": "error",
      "@typescript-eslint/no-unsafe-call": "error",
      "@typescript-eslint/no-unsafe-member-access": "error",
      "@typescript-eslint/no-unsafe-return": "error",
      "@typescript-eslint/ban-ts-comment": [
        "error",
        { "ts-expect-error": "allow-with-description", "ts-ignore": true },
      ],
      "no-console": "error",
    },
  },
  {
    name: "shipjaw/domain-boundary",
    files: ["**/domain/**/*.{ts,tsx}"],
    ignores: TEST_FILES,
    rules: {
      "no-restricted-imports": boundary(
        "domain/ is pure: no framework, ORM or outer-layer import. Move the I/O behind a port in application/ports/.",
        { groups: ["@nestjs/*", "**/application/**"] },
      ),
      "no-restricted-globals": [
        "error",
        { name: "fetch", message: "domain/ does no I/O. Call it from infrastructure/ behind a port." },
      ],
    },
  },
  {
    name: "shipjaw/application-boundary",
    files: ["**/application/**/*.{ts,tsx}"],
    ignores: TEST_FILES,
    rules: {
      "no-restricted-imports": boundary(
        "application/ depends on domain/ and its own ports only. Inject the implementation from composition.ts.",
      ),
    },
  },
  { ignores: [".next/**", "dist/**", "coverage/**", "playwright-report/**"] },
);
