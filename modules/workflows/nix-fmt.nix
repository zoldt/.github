{
  flake.actions-nix.workflows.".github/workflows/nix-fmt.yml" = {
    name = "nix-fmt";

    on = {
      workflow_call = {
        inputs = {
          runs-on = {
            description = "GitHub Actions runner label";
            required = false;
            type = "string";
            default = "ubuntu-latest";
          };
        };
      };
    };

    permissions = {
      contents = "read";
    };

    # Stub job so actions.nix renders a valid workflow_call YAML before nix fmt parity checks are wired.
    jobs.nix-fmt = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        {
          name = "Stub";
          run = "echo 'nix-fmt workflow stub'";
        }
      ];
    };
  };
}
