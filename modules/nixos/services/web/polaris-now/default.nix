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
  glossaryDir = "/var/lib/glossary";
  glossarySource = "100.118.122.19:/home/thein3rovert/vault/thein3rovert-brain/00-inbox/Fleeting/glossary/";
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
        "${glossaryDir}:/data/glossary:ro"
      ];
      extraOptions = [
        "--network=polaris"
      ];
      environment = {
        NOW_ADDR = ":3535";
        NOW_DB_PATH = "/data/now.db";
        NOW_UPLOADS_DIR = "/data/uploads";
        GLOSSARY_DIR = "/data/glossary";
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
      "d ${glossaryDir} 0755 root root -"
    ];


    # Sync glossary markdown from trikru (Obsidian hub) over Tailscale SSH.
    # Polaris re-reads /data/glossary per request; no restart needed on sync.
    systemd.services.glossary-sync = {
      description = "Sync glossary files from trikru to bellamy";
      after = [ "network-online.target" "tailscaled.service" ];
      wants = [ "network-online.target" "tailscaled.service" ];
      serviceConfig.Type = "oneshot";
      path = [ pkgs.openssh pkgs.rsync ];
      script = ''
        ${lib.getExe pkgs.rsync} -a --delete \
          -e "${lib.getExe pkgs.openssh} -o ConnectTimeout=15 -o BatchMode=yes -o StrictHostKeyChecking=accept-new" \
          "${glossarySource}" \
          "${glossaryDir}/"
      '';
    };

    systemd.timers.glossary-sync = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "2min";
        OnUnitActiveSec = "5min";
        Persistent = true;
      };
    };

    # Declaratively ensure the internal Podman bridge network exists (DNS enabled by default).
    systemd.services.podman-network-polaris = {
      description = "Ensure Podman bridge network polaris exists";
      after = [ "network.target" ];
      wantedBy = [
        "podman-polaris-now.service"
        "podman-blog.service"
      ];
      before = [
        "podman-polaris-now.service"
        "podman-blog.service"
      ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        ${lib.getExe pkgs.podman} network exists polaris || ${lib.getExe pkgs.podman} network create polaris
      '';
    };

    # Wait for tailscaled and the polaris bridge network before starting.
    systemd.services.podman-polaris-now = {
      after = [
        "tailscaled.service"
        "podman-network-polaris.service"
      ];
      wants = [
        "tailscaled.service"
        "podman-network-polaris.service"
      ];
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
