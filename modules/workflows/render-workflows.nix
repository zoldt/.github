{
  flake.actions-nix.workflows.".github/workflows/render-workflows.yml" = {
    name = "render-workflows";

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

    # Stub job so actions.nix renders a valid workflow_call YAML before render-workflows parity checks are wired.
    jobs.render-workflows = {
      runs-on = "\${{ inputs.runs-on }}";
      steps = [
        {
          name = "Stub";
          run = "echo 'render-workflows workflow stub'";
        }
      ];
    };
  };
}
