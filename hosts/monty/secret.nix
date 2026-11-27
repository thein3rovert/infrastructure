{ self, ... }:
{
  age = {
    # NOTE: generate /home/thein3rovert/.ssh/thein3rovert_monty on monty and
    # add its public key as recipient to these age files in secret-vault
    # before first deploy (same onboarding as zeke).
    identityPaths = [
      "/home/thein3rovert/.ssh/thein3rovert_monty"
    ];
    secrets = {
      tailscale = {
        file = "${self.inputs.secrets}/tailscale/shared/tailscale-auth.age";
        path = "/home/thein3rovert/.secrets/tailscale-auth";
      };
      n8n = {
        file = "${self.inputs.secrets}/n8n/n8n.age";
      };
    };
  };
}
