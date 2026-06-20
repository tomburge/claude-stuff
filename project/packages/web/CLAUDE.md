# packages/web/ — TypeScript conventions

- `strict: true` with `verbatimModuleSyntax`; `import type` for type-only imports
  and `erasableSyntaxOnly` so files run under Node's type stripping. Type-check
  with `tsc --noEmit` — stripping doesn't. Prefer `unknown` over `any` and union
  literals / `as const` over `enum`. No `any`, `// @ts-ignore`, or `enum` in new
  code.
