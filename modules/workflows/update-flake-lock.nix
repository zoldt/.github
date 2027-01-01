{
  flake.actions-nix.workflows.".github/workflows/update-flake-lock.yml" = {
    name = "update-flake-lock";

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

    # Expand to contents: write and pull-requests: write when automated flake.lock PR creation is implemented.
    permissions = {
      contents = "read";
    };

    # Stub job so actions.nix renders a valid workflow_call YAML before flake.lock PR automation is wired.
    jobs.update-flake-lock = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        {
          name = "Stub";
          run = "echo 'update-flake-lock workflow stub'";
        }
      ];
    };
  };
}
