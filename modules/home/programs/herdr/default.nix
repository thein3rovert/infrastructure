{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  options.homeSetup.programs.herdr.enable = lib.mkEnableOption "Herdr config";

  config = lib.mkIf config.homeSetup.programs.herdr.enable {
    programs.herdr = {
      enable = true;
      package = inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default;
      mutableSettings = true;
      settings = {
        onboarding = false;
        theme.name = "tokyo-night"; # match tmux Tokyo Night
        keys = {
          prefix = "ctrl+y"; # match live tmux C-y (not repo C-a)
          # splits: tmux | (-) + keep herdr defaults
          split_vertical = [
            "prefix+v"
            "prefix+shift+backslash"
          ]; # | = shift+\
          split_horizontal = "prefix+minus"; # same as tmux -
          # vim nav: keep prefix+h/l, Alt+hjkl/arrows for all (tmux -n M-* habit)
          # prefix+j/k freed for jump (goto) + kill (close) per your habit
          focus_pane_left = [
            "prefix+h"
            "alt+h"
            "alt+left"
          ];
          focus_pane_down = [
            "alt+j"
            "alt+down"
          ];
          focus_pane_up = [
            "alt+k"
            "alt+up"
          ];
          focus_pane_right = [
            "prefix+l"
            "alt+l"
            "alt+right"
          ];
          # jump = goto on j (g freed for lazygit)
          goto = "prefix+j";
          # kill pane on both x (default) + k (tmux habit)
          close_pane = [
            "prefix+x"
            "prefix+k"
          ];
          # zoom/fullscreen on both z (default) + f
          zoom = [
            "prefix+z"
            "prefix+f"
          ];
          # naming with shift+n (tmux rename-session habit)
          # new workspace on w; rename on shift+w (default) + shift+n
          new_workspace = "prefix+w"; # tmux-ish: w = new workspace
          workspace_picker = "prefix+alt+w"; # default was prefix+w
          rename_workspace = [
            "prefix+shift+w"
            "prefix+shift+n"
          ];
          # sidebar toggle on e (b left alone for now)
          toggle_sidebar = "prefix+e";
          # free prefix+o (was notification) for opencode popup like tmux prefix+o
          open_notification_target = "prefix+shift+o";
          # keep sidebar on prefix+b, backlog on shift+b (tmux prefix+b)
          # tmux prefix+p cheatsheet covered by herdr prefix+? help, keep tab nav
        };
        keys.command = [
          {
            key = "prefix+g";
            type = "popup";
            command = "lazygit";
            description = "lazygit popup (tmux prefix+g habit)";
            width = "80%";
            height = "80%";
          }
          {
            key = "prefix+o";
            type = "shell";
            command = ''CWD="$HERDR_ACTIVE_PANE_CWD"; [ -z "$CWD" ] && CWD="$HOME"; SPLIT_JSON=$(herdr pane split --direction right --ratio 0.73 --cwd "$CWD" --focus) && PANE_ID=$(echo "$SPLIT_JSON" | python3 -c "import json,sys; print(json.load(sys.stdin)['result']['pane']['pane_id'])") && herdr pane run "$PANE_ID" opencode'';
            description = "opencode in side pane (tmux prefix+o)";
          }
          {
            key = "prefix+b";
            type = "popup";
            command = "backlog board";
            description = "backlog popup (prefix+b)";
            width = "90%";
            height = "90%";
          }
          {
            key = "prefix+t";
            type = "popup";
            command = "zsh";
            description = "quick terminal popup";
            width = "75%";
            height = "75%";
          }
        ];
      };
    };
  };
}
