{
  config,
  lib,
  ...
}:
let
  palette = config.homeSetup.thein3rovert.theme.palette;
in
{
  options.homeSetup.programs.fzf.enable = lib.mkEnableOption "Fzf system config";

  config = lib.mkIf config.homeSetup.programs.fzf.enable {

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    # Colours come from the curated theme preset palette.
    # NOTE: home-manager's fzf module ships gruvbox-themed FZF_DEFAULT_OPTS
    # by default, so we mkForce a merged value: keep its bat preview + copy
    # binds, swap the colours for the selected preset.
    home.sessionVariables.FZF_DEFAULT_OPTS =
      lib.mkForce "--preview='bat --color=always -n {}' --bind 'ctrl-/:toggle-preview' --header 'Press CTRL-Y to copy command into clipboard' --bind 'ctrl-y:execute-silent(echo -n {2..} | wl-copy)+abort' --color=fg:${palette.fg0},bg:${palette.bg},hl:${palette.accent2} --color=fg+:${palette.fg0},bg+:${palette.bg2},hl+:${palette.aqua} --color=info:${palette.accent},prompt:${palette.aqua},pointer:${palette.aqua} --color=marker:${palette.green},spinner:${palette.green},header:${palette.green} --color=border:${palette.bg2},label:${palette.fg0},query:${palette.fg0}";
  };
}
