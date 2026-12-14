---
paths:
  - "package.json"
  - "pnpm-workspace.yaml"
---

# Dependency Management Details

JSR packages (like `@std/yaml`) use the `jsr:` protocol in the catalog, e.g. `"@std/yaml": jsr:@std/yaml@^1`.

When adding a dependency, look up its latest version with `npm view <package-name> version` instead of guessing.
