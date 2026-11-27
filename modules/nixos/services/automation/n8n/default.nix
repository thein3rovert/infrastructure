{
  config,
  lib,
  ...
}:
let
  cfg = config.nixosSetup.services.n8n;
  port = config.homelab.servicePorts.n8n;
  vHost = config.myDns.networkMap.localNetworkMap.n8n.vHost;
in
{
  options.nixosSetup.services.n8n = {
    enable = lib.mkEnableOption "n8n automation (container)";

    imageTag = lib.mkOption {
      type = lib.types.str;
      default = "latest";
      description = "n8n image tag. Tracks upstream so Agents stay current; pin to e.g. 2.34.1 to freeze.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d /var/lib/n8n 0755 root root -"
    ];

    virtualisation.oci-containers.containers.n8n = {
      image = "docker.io/n8nio/n8n:${cfg.imageTag}";
      ports = [ "${toString port}:5678" ];
      volumes = [
        "/var/lib/n8n:/home/node/.n8n"
      ];
      environment = {
        N8N_PORT = "5678";
        N8N_HOST = vHost;
        N8N_PROTOCOL = "https";
        WEBHOOK_URL = "https://${vHost}";
        N8N_RUNNERS_MODE = "internal";
      };
      environmentFiles = [ config.age.secrets.n8n.path ];
      autoStart = true;
    };

    networking.firewall.allowedTCPPorts = [ port ];
  };
}
