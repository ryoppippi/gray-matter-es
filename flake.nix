{
  description = "ES-only gray-matter";

  nixConfig = {
    extra-substituters = [ "https://ryoppippi.cachix.org" ];
    extra-trusted-public-keys = [
      "ryoppippi.cachix.org-1:b2LbtWNvJeL/qb1B6TYOMK+apaCps4SCbzlPRfSQIms="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    # NOTE(2026-12-04): Keep repo-hooks on its own nixpkgs. Its hk then matches the build on ryoppippi.cachix.org instead of compiling locally.
    repo-hooks.url = "github:x-ryoppippi/repo-hooks.nix";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      imports = [ inputs.treefmt-nix.flakeModule ];

      perSystem =
        {
          config,
          lib,
          pkgs,
          system,
          ...
        }:
        let
          pnpmCommand =
            name: text:
            lib.getExe (
              pkgs.writeShellApplication {
                name = "gray-matter-es-hook-${name}";
                runtimeInputs = [
                  pkgs.nodejs_24
                  pkgs.pnpm_10
                ];
                inherit text;
              }
            );
          treefmt = lib.getExe config.treefmt.build.wrapper;
          repoHooks = inputs.repo-hooks.lib.mkRepoHooks {
            # NOTE(2026-12-04): repo-hooks' own nixpkgs, not this flake's: the hook events are registered with this pkgs' Git, which must be 2.54 or later, and the tools below stay on this flake's pins.
            pkgs = inputs.repo-hooks.inputs.nixpkgs.legacyPackages.${system};
            hk = inputs.repo-hooks.packages.${system}.hk;
            schema = "${inputs.repo-hooks.inputs.hk}/pkl/Config.pkl";
            settings.hooks.pre-commit = {
              fix = true;
              stash = "git";
              steps = {
                treefmt = {
                  glob = "**/*";
                  check = "${treefmt} --fail-on-change --no-cache {{files}}";
                  fix = "${treefmt} {{files}}";
                };
                typos = {
                  types = [ "text" ];
                  depends = [ "treefmt" ];
                  check = "${lib.getExe pkgs.typos} --force-exclude {{files}}";
                };
                gitleaks = {
                  depends = [ "treefmt" ];
                  check = "${lib.getExe pkgs.gitleaks} protect --staged --config .gitleaks.toml";
                };
                knip = {
                  depends = [ "treefmt" ];
                  check = pnpmCommand "knip" "pnpm run lint:knip";
                };
                vitest = {
                  depends = [ "treefmt" ];
                  check = pnpmCommand "vitest" "pnpm run test run";
                };
              };
            };
          };
        in
        {
          treefmt = {
            projectRootFile = "flake.nix";
            programs = {
              nixfmt.enable = true;
            };
            settings.formatter.oxfmt = {
              command = "${pkgs.oxfmt}/bin/oxfmt";
              includes = [
                "*.md"
                "*.yml"
                "*.yaml"
                "*.json"
                "*.jsonc"
                "*.ts"
                "*.tsx"
                "*.js"
                "*.jsx"
              ];
              excludes = [ "CHANGELOG.md" ];
            };
          };

          devShells.default = pkgs.mkShellNoCC {
            buildInputs = with pkgs; [
              # runtime
              nodejs_24
              pnpm_10
              typescript-go

              # formatting and linting tools
              oxlint
              oxfmt

              # security
              gitleaks

              # spell checking
              typos
              typos-lsp

              repoHooks.runner
            ];

            shellHook = ''
              echo "gray-matter-es dev shell"

              # Install dependencies only if node_modules/.pnpm/lock.yaml is older than pnpm-lock.yaml
              if [ ! -f node_modules/.pnpm/lock.yaml ] || [ pnpm-lock.yaml -nt node_modules/.pnpm/lock.yaml ]; then
                echo "Installing dependencies..."
                pnpm install --frozen-lockfile
              fi

              ${repoHooks.shellHook}
            '';
          };
        };
    };
}
