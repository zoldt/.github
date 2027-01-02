# Flake-parts, flake-file, import-tree, actions.nix, and terranix bootstrap.
{
  self,
  config,
  inputs,
  ...
}:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.actions-nix.flakeModules.default
    inputs.terranix.flakeModule
  ];

  flake-file = {
    description = "Reusable GitHub Actions workflows and GitHub OpenTofu stack for zoldt/*";
    inputs = {
      nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
      actions-nix = {
        url = "github:nialov/actions.nix";
        inputs.nixpkgs.follows = "nixpkgs";
        inputs.flake-parts.follows = "flake-parts";
      };
      terranix = {
        url = "github:terranix/terranix";
        inputs.nixpkgs.follows = "nixpkgs";
        inputs.flake-parts.follows = "flake-parts";
        inputs.import-tree.follows = "import-tree";
      };
    };
  };

  # Enforce YAML parity via `checks.<system>.actions` and CI instead of git hooks.
  flake.actions-nix.pre-commit.enable = false;

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;

      # actions-nix's flakeModule provides render-workflows only; wire build.check explicitly.
      checks.actions =
        (inputs.actions-nix.lib.evalModule pkgs config.flake.actions-nix).config.build.check self;
    };
}
