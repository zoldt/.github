# GitHub OpenTofu stack stub via terranix (never run apply/destroy without approval).
{ ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      terranix = {
        # Keep devShells.default and apps clean; expose packages.<system>.github
        # with .plan / .apply / .destroy passthru instead.
        exportDevShells = false;
        exportApps = false;

        terranixConfigurations.github = {
          terraformWrapper.package = pkgs.opentofu;
          modules = [ ./_github/default.nix ];
        };
      };
    };
}
