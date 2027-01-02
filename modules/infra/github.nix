# GitHub OpenTofu stack via terranix (`packages.<system>.github`).
{
  perSystem =
    { pkgs, ... }:
    {
      # Prevent terranix from colliding with `devShells.default` or emitting
      # redundant `apps` wrappers alongside `packages.<system>.github`.
      terranix.exportDevShells = false;
      terranix.exportApps = false;

      terranix.terranixConfigurations.github = {
        terraformWrapper.package = pkgs.opentofu.withPlugins (p: [ p.integrations_github ]);
        modules = [ ./_github.nix ];
      };
    };
}
