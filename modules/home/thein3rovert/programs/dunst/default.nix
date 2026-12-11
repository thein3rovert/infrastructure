{
  config,
  lib,
  pkgs,
  ...
}:
let
  palette = config.homeSetup.thein3rovert.theme.palette;
in
{
  options.homeSetup.thein3rovert.programs.dunst.enable =
    lib.mkEnableOption "Dunst notifications for main user thein3rovert";

  config = lib.mkIf config.homeSetup.thein3rovert.programs.dunst.enable {
    # Dunst has no config `include`; the daemon reads the mutable
    # dunstrc-current symlink that theme-switch flips between the
    # per-preset dunstrc-<preset> files generated in ../theme.
    systemd.user.services.dunst.Service.ExecStart = lib.mkForce [
      "${pkgs.dunst}/bin/dunst -config %h/.config/dunst/dunstrc-current"
    ];

    services.dunst = {
      enable = true;
      settings = {
        global = {
          font = "JetBrainsMono Nerd Font 10";
          frame_color = palette.accent;
          separator_color = palette.bg2;
          corner_radius = 10;
          background = palette.bg;
          foreground = palette.fg0;
        };
        urgency_low = {
          background = palette.bg;
          foreground = palette.fg1;
          frame_color = palette.fg3;
          timeout = 5;
        };
        urgency_normal = {
          background = palette.bg;
          foreground = palette.fg0;
          frame_color = palette.accent;
          timeout = 5;
        };
        urgency_critical = {
          background = palette.bg;
          foreground = palette.red;
          frame_color = palette.red;
          timeout = 0;
        };
      };
    };
  };
}
