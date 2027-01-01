let
  shared = import ./_shared.nix;
in
{
  flake.actions-nix.workflows.".github/workflows/nix-flake-check.yml" = {
    name = "nix-flake-check";

    on = {
      workflow_call = {
        inputs = {
          runs-on = {
            description = "GitHub Actions runner label";
            required = false;
            type = "string";
            default = "ubuntu-latest";
          };
          extra-nix-config = {
            description = "Additional configuration lines appended to /etc/nix/nix.conf";
            required = false;
            type = "string";
            default = "";
          };
          flake-check-args = {
            description = "Additional arguments passed to nix flake check";
            required = false;
            type = "string";
            default = "";
          };
        };
      };
    };

    # Read-only contents access is sufficient to check out the repo and run nix flake check.
    permissions = {
      contents = "read";
    };

    jobs.nix-flake-check = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        {
          uses = shared.actions.checkout;
        }
        {
          uses = shared.actions.installNix;
          "with" = {
            github_access_token = "\${{ secrets.GITHUB_TOKEN }}";
            extra_nix_config = "\${{ inputs.extra-nix-config }}";
          };
        }
        {
          name = "Run nix flake check";
          run = "nix flake check \${{ inputs.flake-check-args }}";
        }
      ];
    };
  };
}
