# Stub GitHub OpenTofu provider configuration (state backend and repos live here).
{
  terraform.required_providers.github = {
    source = "integrations/github";
    version = "~> 6.0";
  };

  provider.github.owner = "zoldt";
}
