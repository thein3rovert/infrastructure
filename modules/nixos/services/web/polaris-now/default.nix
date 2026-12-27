{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.nixosSetup.services.polaris-now;
  imageName = "ghcr.io/thein3rovert/polaris/now";
  port = config.homelab.containerPorts.polaris-now;
  bellamyTs = config.homelab.ipAddresses.bellamy.tailscaleIp;
  dataDir = "/var/lib/polaris-now";
in
{
  options.nixosSetup.services.polaris-now = {
    enable = lib.mkEnableOption "Polaris /now micro-blog CMS";
    imageTag = lib.mkOption {
      type = lib.types.str;
      default = "latest";
      description = "Image tag for ghcr.io/thein3rovert/polaris/now";
    };
    adminPassword = lib.mkOption {
      type = lib.types.str;
      default = "12345";
      description = "Temporary ADMIN_PASSWORD until environmentFile (agenix) is wired";
    };
    environmentFile = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optional agenix env file supplying ADMIN_PASSWORD and NOW_API_KEY";
    };
  };

  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.containers.polaris-now = {
      image = "${imageName}:${cfg.imageTag}";
      # Bind only to Tailscale + loopback so /admin is never reachable on bellamy's public IP.
      ports = [
        "${bellamyTs}:${toString port}:3535"
        "127.0.0.1:${toString port}:3535"
      ];
      volumes = [
        "${dataDir}:/data"
      ];
      extraOptions = [
        "--network=traefik_proxy"
      ];
      environment = {
        NOW_ADDR = ":3535";
        NOW_DB_PATH = "/data/now.db";
        NOW_UPLOADS_DIR = "/data/uploads";
        NOW_SITE_URL = "http://${config.myDns.networkMap.localNetworkMap.polaris-now.vHost}";
      }
      // lib.optionalAttrs (cfg.environmentFile == null) {
        ADMIN_PASSWORD = cfg.adminPassword;
      };
      environmentFiles = lib.optional (cfg.environmentFile != null) cfg.environmentFile;
      autoStart = true;
    };

    # Match container USER polaris (uid/gid 1000)
    systemd.tmpfiles.rules = [
      "d ${dataDir} 0755 1000 1000 -"
      "d ${dataDir}/uploads 0755 1000 1000 -"
    ];

    # Wait for tailscaled so the Tailscale IP bind succeeds cleanly on cold boot.
    systemd.services.podman-polaris-now = {
      after = [ "tailscaled.service" ];
      wants = [ "tailscaled.service" ];
    };

    # Auto-update: poll GHCR on a timer and restart only when the digest changed.
    systemd.services.polaris-now-image-update = {
      description = "Pull the latest polaris-now image and restart if it changed";
      serviceConfig.Type = "oneshot";
      script = ''
        old="$(${lib.getExe pkgs.podman} image inspect ${imageName}:${cfg.imageTag} --format '{{.Id}}' 2>/dev/null || echo missing)"
        ${lib.getExe pkgs.podman} pull ${imageName}:${cfg.imageTag}
        new="$(${lib.getExe pkgs.podman} image inspect ${imageName}:${cfg.imageTag} --format '{{.Id}}')"
        if [ "$old" != "$new" ]; then
          ${lib.getExe' pkgs.systemd "systemctl"} restart podman-polaris-now.service
        fi
      '';
    };

    systemd.timers.polaris-now-image-update = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "5min";
        OnUnitActiveSec = "10min";
        RandomizedDelaySec = "2min";
      };
    };
  };
}
