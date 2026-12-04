# Git Workflow

## Git Hooks

The hooks are defined under `repo-hooks` in `flake.nix` and run by [hk](https://hk.jdx.dev) through [repo-hooks.nix](https://github.com/x-ryoppippi/repo-hooks.nix). They call their tools from the Nix store, so `git commit` works outside the dev shell.

- Enter the dev shell (`nix develop`) once in each worktree before committing. It registers the hooks for that worktree and installs `node_modules`, which the vitest and knip hooks need; until then the hooks refuse the commit.
- The hooks are Git config-based hooks and need Git 2.54 or later. Older Git skips them without a warning, so the commit goes in unchecked; entering the dev shell warns when the `git` on PATH is older, but editors and other tools commit with their own Git.
- The pre-commit hook formats the staged files with treefmt and stages the result.
