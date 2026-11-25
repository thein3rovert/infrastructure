# ==============================================================================
# TAILCAT INBOX - HOME-MANAGER SYSTEMD USER SERVICE
# ==============================================================================
# Persistent tailcat file drop-box as a systemd user service.
#
# USAGE:
#   1. Enable in host home config (e.g., hosts/nixos/home.nix):
#      homeSetup.systemd.tailcat-inbox.enable = true;
#
#   2. Deploy:
#      nh os switch
#
#   3. Manage:
#      systemctl --user status tailcat-inbox
#      journalctl --user -u tailcat-inbox -f
#
# NOTES:
#   - Service runs as your user (not root)
#   - Uses saved key "default" so the address stays stable across restarts
#     (generated once with --fixed-region if missing)
#   - Inbox accepts single files (flat) and directory trees (--accept-dirs)
#   - Address is a secret: never print, cat or log self.addr
# ==============================================================================
{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.homeSetup.systemd.tailcat-inbox;
  inboxDir = "/home/thein3rovert/Documents/project/tailcat-inbox";
  setupScript = pkgs.writeShellScript "tailcat-inbox-setup" ''
    mkdir -p ${inboxDir}
    mkdir -p "$HOME/.config/tailcat"
    test -f "$HOME/.config/tailcat/keys/default.private.json" || ${pkgs.tailcat}/bin/tailcat genkey --key=default --fixed-region >/dev/null
  '';
in
{
  options.homeSetup.systemd.tailcat-inbox = {
    enable = mkEnableOption "Tailcat persistent file inbox";
  };

  config = mkIf cfg.enable {
    systemd.user.services.tailcat-inbox = {
      Unit = {
        Description = "Tailcat persistent file inbox";
        After = [ "network-online.target" ];
        Wants = [ "network-online.target" ];
      };

      Service = {
        Type = "simple";
        ExecStartPre = "${setupScript}";
        ExecStart = "${pkgs.tailcat}/bin/tailcat recv --accept-dirs --log ${inboxDir}";
        Environment = [
          "TAILCAT_ADDR_FILE=%h/.config/tailcat/self.addr"
        ];
        Restart = "on-failure";
        RestartSec = 10;
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
