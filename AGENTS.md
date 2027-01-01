# Agent instructions

Reusable GitHub Actions workflows and shared organization files for `zoldt/*`.
Part of Trent's Nix fleet composed in [zoldt/zen](https://github.com/zoldt/zen);
see [README.md](README.md) for exports, layout, and commands.

## Scope and boundaries

This repository owns reusable GitHub Actions workflows (`on.workflow_call`)
authored with [nialov/actions.nix](https://github.com/nialov/actions.nix) and
shared repo/community health files for `zoldt/*`. Do not put host configs,
packages, Terraform stacks, or secrets here; never add `zoldt/zen` as a flake
input.

## Core principles

- **One way to do each thing.** Follow these rules even when nearby code
  doesn't; update `AGENTS.md` in the same change when a rule changes.
- **Research upstream APIs before writing code.** Inspect actual exports,
  options, and docs before writing custom glue or wrappers; prefer upstream
  primitives and say what you checked if nothing fits.
- **Code is the docs.** Put *why* in comments beside the code; keep
  `README.md` as an export/layout/command map and `AGENTS.md` for rules.
- **Names and formatting.** Use kebab-case for files, modules, and options.
  Format with `nix fmt` (`alejandra`).

## Look up current docs first

Check live docs via `.mcp.json` or upstream before guessing options:

- **Context7 MCP** (`https://mcp.context7.com/mcp`):
  - `/cachix/install-nix-action` — Nix installer action inputs
  - `/denful/flake-file` — declarative `flake.nix` generation
  - `/denful/import-tree` — module tree auto-discovery
- **DeepWiki MCP** (`https://mcp.deepwiki.com/mcp`):
  - `nialov/actions.nix`
- **Official docs**: https://flake.parts/options/actions-nix.html

## Conventions and planned layout

- **Enumerate every export in [README.md](README.md)**: list every reusable
  workflow and flake output (`packages.<system>.render-workflows`,
  `checks.<system>.actions`), keep caller workflows thin, and stub initial
  workflows cleanly before expanding them.
- Author workflows in Nix via `actions-nix` (`flakeModules.default` or
  `actions-nix.lib.evalModule`), `flake-file` (`nix run .#write-flake`), and
  `import-tree`. Never edit `flake.nix` or `.github/workflows/*.yml` by hand.
- Regenerate workflow YAML with `nix run .#render-workflows` and commit the
  rendered files.
- **No git hooks**: keep `flake.actions-nix.pre-commit.enable = false` and
  enforce rendered YAML parity in CI and `nix flake check` (via `actions.nix`'s
  `build.check self`).
- Pin every third-party action by full commit SHA (with a version tag comment)
  in `modules/workflows/_shared.nix`.
- Write reusable workflows with `on.workflow_call`, typed `inputs`, minimal
  `permissions`, and no hardcoded repo names so callers invoke
  `uses: zoldt/.github/.github/workflows/<name>.yml@<sha>`.

```text
modules/
  dendritic.nix       # flake-file + import-tree + actions.nix bootstrap, alejandra formatter, dev shell
  workflows/
    _shared.nix       # pinned third-party action SHAs
    <name>.nix        # one module per reusable workflow
```

## Workflow and verification

- Stage new `.nix` and rendered `.yml` files explicitly by name
  (`git add <file>`, never `git add -A`) — flakes only see Git-tracked files.
- Run `nix run .#render-workflows`, `nix fmt`, and `nix flake check` before
  pushing.
- Land changes on `main` via pull requests on topic branches.
- Use non-interactive shell flags (`cp -f`, `mv -f`, `rm -f`, `rm -rf`,
  `ssh -o BatchMode=yes`).
