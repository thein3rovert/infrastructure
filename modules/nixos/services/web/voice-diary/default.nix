{
  config,
  lib,
  ...
}:
let
  cfg = config.nixosSetup.services.voice-diary;
  port = config.homelab.containerPorts.voice-diary;
  dataDir = "/var/lib/voice-diary";
in
{
  options.nixosSetup.services.voice-diary = {
    enable = lib.mkEnableOption "Simple Voice Diary (private voice journal)";
    imageTag = lib.mkOption {
      type = lib.types.str;
      default = "latest";
      description = "Image tag for ghcr.io/marecekw/simple-voice-diary (pin a version, e.g. 0.1.0, for stability)";
    };
  };

  config = lib.mkIf cfg.enable {
    virtualisation.oci-containers.containers.voice-diary = {
      image = "ghcr.io/marecekw/simple-voice-diary:${cfg.imageTag}";
      ports = [ "${toString port}:8080" ];
      volumes = [ "${dataDir}:/data" ];
      environment = {
        TRUST_PROXY = "1";
        PORT = "8080";
        MAX_UPLOAD_MB = "200";
        LOG_LEVEL = "log";
      };
      autoStart = true;
    };
    systemd.tmpfiles.rules = [
      "d ${dataDir} 0755 root root -"
    ];
    networking.firewall.allowedTCPPorts = [ port ];
  };
}
