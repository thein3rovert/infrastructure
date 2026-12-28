# ==============================================================================
# HYPRLAND SESSION - HOME-MANAGER SYSTEMD USER TARGET
# ==============================================================================
# Ties a running Hyprland session to graphical-session.target, so user services
# that require a graphical session can start.
#
# WHY:
#   xdg-desktop-portal >= 1.22 has Requisite=graphical-session.target. Hyprland
#   with a hand-written hyprland.lua never activates that target, so the portal
#   (screen sharing, file pickers) refused to start.
#
# USAGE:
#   1. Enable in host home config (e.g., hosts/nixos/home.nix):
#      homeSetup.systemd.hyprland-session.enable = true;
#
#   2. Start it from Hyprland on login (~/.config/hypr/hyprland.lua):
#      hl.exec_cmd("dbus-update-activation-environment --systemd --all && systemctl --user stop hyprland-session.target && systemctl --user start hyprland-session.target")
#
#   3. Check:
#      systemctl --user status hyprland-session.target graphical-session.target
# ==============================================================================
{
  config,
  lib,
  ...
}:
with lib;
let
  cfg = config.homeSetup.systemd.hyprland-session;
in
{
  options.homeSetup.systemd.hyprland-session = {
    enable = mkEnableOption "hyprland-session.target bound to graphical-session.target";
  };

  config = mkIf cfg.enable {
    # Same unit Home Manager's wayland.windowManager.hyprland module defines.
    systemd.user.targets.hyprland-session.Unit = {
      Description = "Hyprland compositor session";
      Documentation = [ "man:systemd.special(7)" ];
      BindsTo = [ "graphical-session.target" ];
      Wants = [ "graphical-session-pre.target" ];
      After = [ "graphical-session-pre.target" ];
    };
  };
}
