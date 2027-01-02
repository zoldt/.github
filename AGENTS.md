# Agent instructions

Reusable GitHub Actions workflows, GitHub Terraform / OpenTofu (`terranix`,
`github` provider), and shared organization files for `zoldt/*`. Part of
Trent's Nix fleet composed in [zoldt/zen](https://github.com/zoldt/zen); see
[README.md](README.md) for exports, layout, and commands.

## Scope and boundaries

This repository owns reusable GitHub Actions workflows (`on.workflow_call`)
authored with [nialov/actions.nix](https://github.com/nialov/actions.nix),
GitHub Terraform / OpenTofu stacks authored with
[terranix](https://terranix.org) (`github` provider), and shared
repo/community health files for `zoldt/*`. Put host configs and all other
Terraform / OpenTofu stacks in `zoldt/zen` (`modules/infra/`), and do not put
packages or secrets here; never add `zoldt/zen` as a flake input.

## Core principles

- **One way to do each thing.** Follow these rules even when nearby code
  doesn't; update `AGENTS.md` in the same change when a rule changes. Ask
  before introducing a new recurring convention.
- **Research upstream APIs before writing code.** Inspect actual public APIs,
  top-level exports, helpers, and live docs before writing custom code,
  wrappers, or glue — do not stop at the first snippet that appears to work.
  Prefer nixpkgs packages, upstream NixOS / Home Manager options, Den
  batteries (`den.batteries.*`), and built-in library helpers over custom code.
  Do not write shell scripts or wrapper boilerplate when a pure flake output
  (`flake.*` + `nix eval --raw`) or direct runnable package (`packages.<name>`)
  already fits. When nothing upstream fits, briefly state what docs or exports
  you checked and why before writing custom code.
- **Code is the docs.** Put *why* in comments beside the code; keep
  `README.md` as an export/layout/command map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, and options.
  Format with `nix fmt` (`pkgs.nixfmt-tree`, official RFC 166 `nixfmt` with
  `[ whitespace ]` and `{ whitespace }`). `flake-file.formatter` uses its
  built-in default `pkgs: pkgs.nixfmt` — do not override it.
- **Scope and verification.** Treat docs-only requests as docs-only, keep
  rules with the component that owns them, and verify the requested outcome on
  the affected target before calling it fixed (reporting separately what was
  edited, checked, and activated).

## Look up current docs first

Check live docs via `.mcp.json` or upstream before guessing options:

- **Context7 MCP** (`https://mcp.context7.com/mcp`):
  - `/cachix/install-nix-action` — Nix installer action inputs
  - `/terranix/terranix` — terranix module options and `flakeModule`
  - `/denful/flake-file` — declarative `flake.nix` generation
  - `/denful/import-tree` — module tree auto-discovery
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `nialov/actions.nix`
  - `terranix/terranix`
- **Official docs**: https://flake.parts/options/actions-nix.html and https://terranix.org

## Conventions and planned layout

- **Auto-discovery (`import-tree`) & layout**: Every `.nix` file under
  `modules/` is imported automatically; prefix helper files or directories
  imported explicitly with `_` so `import-tree` skips them. Keep flake wiring
  flat in `modules/` and put implementation details (including `dev-shells/`,
  never installed system-wide) in domain directories. Any module that only
  exists to provide a function for other modules must live in a `lib/`
  (auto-imported, exposing `flake.lib.*`) or `_lib/` (skipped by `import-tree`,
  imported explicitly) directory, named `<function-name>.nix` in kebab-case
  matching the function it provides.
- **Dev shell convention**: `modules/dev-shells/nix.nix` exposes
  `devShells.<system>.nix` (aliased to `devShells.<system>.default`),
  inherits from [zoldt/dev.nix](https://github.com/zoldt/dev.nix)
  (`inputsFrom = [ inputs.dev.devShells.${system}.nix ]` or includes
  `inputs'.dev.packages.default`), and adds `pkgs.opentofu` so Trent's `nvf`
  Neovim, `nixd`, `nixfmt`, and `nixfmt-tree` are always available in the
  shell.
- **Flake output placement**: Use `flake.*` (no `perSystem`) for pure
  system-independent outputs; use `perSystem` for repo utilities
  (`devShells.*`, `formatter = pkgs.nixfmt-tree`, standalone runnable
  `packages.<name>`). Expose runnable scripts/CLIs directly as
  `packages.<name>` rather than adding redundant `apps.<name>` wrappers.
- **Enumerate every export in [README.md](README.md)**: list every reusable
  workflow and flake output (`packages.<system>.render-workflows`,
  `packages.<system>.github`, `checks.<system>.actions`), keep caller workflows
  thin, and stub initial workflows cleanly before expanding them.
- Author workflows in Nix via `actions-nix` (`flakeModules.default` or
  `actions-nix.lib.evalModule`), `flake-file`, and `import-tree`. Set
  `flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";`
  and use `github:denful/flake-file` (not the legacy `github:vic/flake-file`
  redirect). Bootstrap a fresh repo once with
  `nix flake init -t github:denful/flake-file#dendritic` (or a minimal
  bootstrap `flake.nix` refreshed with `nix run .#write-flake`); thereafter
  never edit `flake.nix` or `.github/workflows/*.yml` by hand.
- Regenerate workflow YAML with `nix run .#render-workflows` and commit the
  rendered files before running `nix flake check`.
- **No git hooks**: keep `flake.actions-nix.pre-commit.enable = false` and
  enforce rendered YAML parity explicitly in `perSystem.checks.actions = (inputs.actions-nix.lib.evalModule pkgs config.flake.actions-nix).config.build.check self;`
  (`actions-nix.flakeModules.default` only auto-exports `packages.render-workflows`).
- Pin every third-party action by full commit SHA (with a version tag comment)
  in `modules/workflows/_shared.nix`.
- Write reusable workflows with `on.workflow_call`, typed `inputs`, minimal
  `permissions`, and no hardcoded repo names so callers invoke
  `uses: zoldt/.github/.github/workflows/<name>.yml@<sha>`.
  `nix-fmt.yml` checks formatting with `nix fmt -- --ci` (upstream
  `nixfmt-tree` CI mode).
- **GitHub Terraform / OpenTofu (`terranix`)**: Import
  `inputs.terranix.flakeModule` and configure `modules/infra/` with
  `terraformWrapper.package = pkgs.opentofu`. Set
  `terranix.exportDevShells = false` and `terranix.exportApps = false` (both
  default to `true` upstream) so `terranix` exposes `packages.<system>.github`
  (with `.plan`/`.apply`/`.destroy` passthru) cleanly without colliding with
  `devShells.default` or adding redundant `apps`. Add a `.gitignore` covering
  `config.tf.json`, `.terraform/`, `.terraform.lock.hcl`, `*.tfstate*`, and
  `*.tfplan`. Never commit `.tfstate`, `.terraform/`, or plaintext credentials;
  never run `tofu apply` or `tofu destroy` without explicit owner approval.

```text
modules/
  dendritic.nix       # flake-file + import-tree + actions.nix + terranix bootstrap, nixfmt-tree formatter
  lib/ / _lib/        # function-only helpers named <function-name>.nix (kebab-case)
  dev-shells/         # repo dev shell (nix.nix: inherits zoldt/dev.nix + opentofu)
  workflows/
    _shared.nix       # pinned third-party action SHAs
    <name>.nix        # one module per reusable workflow
  infra/              # terranix wiring and github provider stack
```

## Workflow and verification

- Stage new `.nix` and rendered `.yml` files explicitly by name
  (`git add <file>`, never `git add -A`) — flakes only see Git-tracked files.
- Run `nix run .#render-workflows`, `nix fmt`, and `nix flake check`
  (including `check-flake-file`) before pushing.
- Land changes on `main` via pull requests on topic branches.
- Use non-interactive shell flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`).
