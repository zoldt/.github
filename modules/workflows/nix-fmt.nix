# Reusable workflow verifying Nix formatting with `nix fmt -- --ci`.
{ ... }:
let
  inherit (import ./_shared.nix) actions;
in
{
  flake.actions-nix.workflows.".github/workflows/nix-fmt.yml" = {
    name = "Nix fmt";

    on.workflow_call.inputs = {
      runs-on = {
        description = "GitHub Actions runner label";
        type = "string";
        default = "ubuntu-latest";
        required = false;
      };
    };

    permissions.contents = "read";

    jobs.fmt = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        { uses = actions.checkout; }
        {
          uses = actions.install-nix;
          "with".github_access_token = "\${{ github.token }}";
        }
        {
          name = "Check formatting";
          run = "nix fmt -- --ci";
        }
      ];
    };
  };
}
