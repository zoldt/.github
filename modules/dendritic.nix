# Flake wiring: flake-file + import-tree + actions.nix + terranix bootstrap.
{
  inputs,
  config,
  self,
  ...
}:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.actions-nix.flakeModules.default
    inputs.terranix.flakeModule
  ];

  flake-file.inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    actions-nix = {
      url = "github:nialov/actions.nix";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
    terranix = {
      url = "github:terranix/terranix";
      inputs = {
        flake-parts.follows = "flake-parts";
        import-tree.follows = "import-tree";
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  # Enforce rendered workflow YAML parity in checks.actions instead of git hooks.
  flake.actions-nix.pre-commit.enable = false;

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree;
      checks.actions =
        (inputs.actions-nix.lib.evalModule pkgs config.flake.actions-nix).config.build.check self;
    };
}
