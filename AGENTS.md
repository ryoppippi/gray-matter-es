# AGENTS.md

## Language

Use **US English** spelling in this project (e.g., "initialize", "serialize", "color"). This is enforced by `typos` in the pre-commit hook.

## Project Overview

This is an ESM-only port of [gray-matter](https://github.com/jonschlinkert/gray-matter) - a library for parsing front-matter from strings or files.

## Tech Stack

- **Build**: tsdown
- **Test**: vitest (in-source testing)
- **YAML**: @std/yaml (from JSR, bundled)
- **Type Check**: tsgo (typescript-go)

## Commands

- `pnpm run test` - Run tests
- `pnpm run build` - Build with tsdown
- `pnpm run lint` - Lint with oxlint(including typecheck)

## Development Environment

Use `nix develop` to enter the development shell. This provides all required tools including `tsgo`.

## Dependency Management

Manage all dependencies through the pnpm catalogs in `pnpm-workspace.yaml`: put the version in the appropriate catalog and reference it from `package.json` as `catalog:<catalog-name>`, not as a version number.

## Additional Rules

| File                                             | Description                                               |
| ------------------------------------------------ | --------------------------------------------------------- |
| [git.md](.claude/rules/git.md)                   | Git hooks                                                 |
| [testing.md](.claude/rules/testing.md)           | In-source testing, property-based testing with fast-check |
| [dependencies.md](.claude/rules/dependencies.md) | JSR dependencies, version lookup                          |
