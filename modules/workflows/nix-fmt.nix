# Stub reusable workflow checking `nix fmt` (`nixfmt-tree`) parity for zoldt/* repositories.
let
  inherit (import ./_shared.nix) actions;
in
{
  flake.actions-nix.workflows.".github/workflows/nix-fmt.yml" = {
    name = "Nix fmt";
    on.workflow_call = {
      inputs = {
        extra-nix-config = {
          description = "Additional nix.conf lines passed to install-nix-action";
          required = false;
          type = "string";
          default = "";
        };
        working-directory = {
          description = "Directory containing the flake to check";
          required = false;
          type = "string";
          default = ".";
        };
      };
      secrets = {
        github-token = {
          description = "Optional token for private flake inputs";
          required = false;
        };
      };
    };
    permissions.contents = "read";
    jobs.fmt = {
      runs-on = "ubuntu-latest";
      defaults.run.working-directory = "\${{ inputs.working-directory }}";
      steps = [
        { uses = actions.checkout; }
        {
          uses = actions.install-nix;
          "with" = {
            extra_nix_config = "\${{ inputs.extra-nix-config }}";
            github_access_token = "\${{ secrets.github-token || github.token }}";
          };
        }
        {
          name = "Check formatting";
          run = "nix fmt -- --ci";
        }
      ];
    };
  };
}
