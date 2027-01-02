# Repo dev shell inheriting Trent's portable nvf + Nix tools from zoldt/dev.nix.
{ inputs, ... }:
{
  flake-file.inputs.dev = {
    url = "github:zoldt/dev.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      devShells.nix = pkgs.mkShell {
        inputsFrom = [ inputs.dev.devShells.${system}.nix ];
        packages = [ pkgs.opentofu ];
      };

      devShells.default = config.devShells.nix;
    };
}
