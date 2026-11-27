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
      # n8n runs as node (uid 1000) inside the container, so it must own
      # the data dir or startup crashes with EACCES on .n8n/config.
      "d /var/lib/n8n 0755 1000 1000 -"
    ];

    virtualisation.oci-containers.containers.n8n = {
      image = "docker.io/n8nio/n8n:${cfg.imageTag}";
      # Host networking (same as technitium on zeke): the container talks
      # to host postgres via localhost, matching the secret's DB_HOST.
      # Port mappings are invalid in host mode, so none here.
      extraOptions = [ "--network=host" ];
      volumes = [
        "/var/lib/n8n:/home/node/.n8n"
      ];
      environment = {
        N8N_PORT = "5678";
        # Node 26 binds IPv6-only by default; Traefik dials the
        # tailscale IPv4 address, so force an IPv4 listener.
        N8N_LISTEN_ADDRESS = "0.0.0.0";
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
