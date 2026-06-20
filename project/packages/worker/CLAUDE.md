# packages/worker/ — Node conventions

- Current LTS, ESM only (`"type": "module"`). Manage deps with **pnpm**. Prefer
  built-in APIs — native `fetch`, `node:test`, `node:` core imports — over new
  dependencies. Run `.ts` scripts directly via native type stripping (types are
  stripped, not checked — see `packages/web/` for the TS rules). No CommonJS
  (`require`/`module.exports`) in new code.
