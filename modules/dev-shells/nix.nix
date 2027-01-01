{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      # Keep nixd and alejandra scoped to the repo dev shell rather than installed system-wide.
      devShells.default = pkgs.mkShellNoCC {
        packages = [
          pkgs.nixd
          pkgs.alejandra
        ];
      };
    };
}
