# Reusable workflow running `nix flake check` for zoldt/* callers.
{ ... }:
let
  inherit (import ./_shared.nix) actions;
in
{
  flake.actions-nix.workflows.".github/workflows/nix-flake-check.yml" = {
    name = "Nix flake check";

    on.workflow_call.inputs = {
      runs-on = {
        description = "GitHub Actions runner label";
        type = "string";
        default = "ubuntu-latest";
        required = false;
      };
    };

    permissions.contents = "read";

    jobs.check = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        { uses = actions.checkout; }
        {
          uses = actions.install-nix;
          "with".github_access_token = "\${{ github.token }}";
        }
        {
          name = "Check flake";
          run = "nix flake check";
        }
      ];
    };
  };
}
