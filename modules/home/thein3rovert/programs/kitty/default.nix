{
  config,
  lib,
  ...
}:
{
  options.homeSetup.thein3rovert.programs.kitty.enable =
    lib.mkEnableOption "Kitty for main user thein3rovert";

  config = lib.mkIf config.homeSetup.thein3rovert.programs.kitty.enable {
    programs.kitty = {
      enable = true;
      settings = {
        # Colours come from the mutable current-preset file written by
        # theme-switch (HM generates kitty/theme-<preset>.conf for every
        # preset in ../theme). No colour keys here, so include order is
        # irrelevant.
        include = "${config.home.homeDirectory}/.config/kitty/theme-current.conf";

        # Other settings
        repaint_delay = "60";
        sync_to_monitor = "no";
        background_opacity = "0.90";
        tab_bar_style = "powerline";
        tab_powerline_style = "round";
        font_family = "JetbrainsMono Nerd Font";
        bold_font = "auto";
        italic_font = "JetBrainsMono NFM Italic";
        bold_italic_font = "JetBrainsMono NFM Bold Italic";
        font_size = "10.0";
        cursor_shape = "beam";
        cursor_beam_thickness = "0.5";
        cursor_blink_interval = "0.5";
        strip_trailing_spaces = "always";
        update_check_interval = "0";
        window_padding_width = "30";
        initial_window_width = "78c";
        initial_window_height = "23c";
      };
    };
  };
}
