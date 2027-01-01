{
  inputs,
  self,
  config,
  ...
}:
{
  imports = [
    inputs.flake-file.flakeModules.dendritic
    inputs.actions-nix.flakeModules.default
  ];

  flake-file = {
    description = "Reusable GitHub Actions workflows and shared organization defaults for zoldt/*";
    # Match perSystem.formatter so `nix fmt` and `checks.<system>.check-flake-file` agree on flake.nix.
    formatter = pkgs: pkgs.alejandra;
    inputs.actions-nix = {
      url = "github:nialov/actions.nix";
      inputs = {
        flake-parts.follows = "flake-parts";
        nixpkgs.follows = "nixpkgs";
      };
    };
  };

  # Enforce YAML parity via `checks.<system>.actions` in CI rather than local git hooks.
  flake.actions-nix.pre-commit.enable = false;

  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.alejandra;
      checks.actions =
        (inputs.actions-nix.lib.evalModule pkgs config.flake.actions-nix).config.build.check self;
    };
}
