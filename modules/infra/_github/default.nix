# Stub GitHub provider configuration for zoldt/* repositories and settings.
{ ... }:
{
  terraform.required_providers.github = {
    source = "integrations/github";
    version = "~> 6.13";
  };

  provider.github.owner = "zoldt";
}
