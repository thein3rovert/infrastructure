{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Curated theme presets. Switch by setting
  # homeSetup.thein3rovert.theme.preset in the host config and rebuilding;
  # kitty/dunst/gtk/starship/fzf/qt and the generated waybar/hypr/rofi
  # palette files all derive from this single palette.
  presets = {
    tokyo-night = {
      # Exact values previously hardcoded across the kitty, dunst, gtk,
      # starship and fzf modules (default stays visually unchanged).
      bg = "#1a1b26";
      bg1 = "#24283b";
      bg2 = "#292e42";
      bg3 = "#414868";
      bg4 = "#565f89";
      fg0 = "#c0caf5";
      fg1 = "#a9b1d6";
      fg2 = "#9aa5ce";
      fg3 = "#565f89";
      fg4 = "#545c7e";
      red = "#f7768e";
      redAlt = "#e54565";
      green = "#9ece6a";
      yellow = "#e0af68";
      orange = "#ff9e64";
      accent = "#7aa2f7";
      accent2 = "#bb9af7";
      aqua = "#7dcfff";
      teal = "#73daca";
      selectionBg = "#7aa2f7";
      selectionFg = "#1a1b26";
      ansi0 = "#15161e";
      ansi1 = "#f7768e";
      ansi2 = "#9ece6a";
      ansi3 = "#e0af68";
      ansi4 = "#7aa2f7";
      ansi5 = "#bb9af7";
      ansi6 = "#7dcfff";
      ansi7 = "#a9b1d6";
      ansi8 = "#414868";
      ansi9 = "#f7768e";
      ansi10 = "#9ece6a";
      ansi11 = "#e0af68";
      ansi12 = "#7aa2f7";
      ansi13 = "#bb9af7";
      ansi14 = "#7dcfff";
      ansi15 = "#c0caf5";
      gtkThemeName = "Tokyonight-Dark";
    };

    gruvbox-dark = {
      bg = "#282828";
      bg1 = "#3c3836";
      bg2 = "#504945";
      bg3 = "#665c54";
      bg4 = "#7c6f64";
      fg0 = "#ebdbb2";
      fg1 = "#d5c4a1";
      fg2 = "#bdae93";
      fg3 = "#a89984";
      fg4 = "#928374";
      red = "#fb4934";
      redAlt = "#cc241d";
      green = "#b8bb26";
      yellow = "#fabd2f";
      orange = "#fe8019";
      accent = "#83a598";
      accent2 = "#d3869b";
      aqua = "#8ec07c";
      teal = "#8ec07c";
      selectionBg = "#83a598";
      selectionFg = "#282828";
      ansi0 = "#282828";
      ansi1 = "#cc241d";
      ansi2 = "#98971a";
      ansi3 = "#d79921";
      ansi4 = "#458588";
      ansi5 = "#b16286";
      ansi6 = "#689d6a";
      ansi7 = "#a89984";
      ansi8 = "#928374";
      ansi9 = "#fb4934";
      ansi10 = "#b8bb26";
      ansi11 = "#fabd2f";
      ansi12 = "#83a598";
      ansi13 = "#d3869b";
      ansi14 = "#8ec07c";
      ansi15 = "#ebdbb2";
      gtkThemeName = "Gruvbox-Dark";
    };


    gruvbox-hard = {
      bg = "#1d2021";
      bg1 = "#282828";
      bg2 = "#3c3836";
      bg3 = "#504945";
      bg4 = "#665c54";
      fg0 = "#ebdbb2";
      fg1 = "#d5c4a1";
      fg2 = "#bdae93";
      fg3 = "#a89984";
      fg4 = "#928374";
      red = "#fb4934";
      redAlt = "#cc241d";
      green = "#b8bb26";
      yellow = "#fabd2f";
      orange = "#fe8019";
      accent = "#83a598";
      accent2 = "#d3869b";
      aqua = "#8ec07c";
      teal = "#8ec07c";
      selectionBg = "#83a598";
      selectionFg = "#1d2021";
      ansi0 = "#1d2021";
      ansi1 = "#cc241d";
      ansi2 = "#98971a";
      ansi3 = "#d79921";
      ansi4 = "#458588";
      ansi5 = "#b16286";
      ansi6 = "#689d6a";
      ansi7 = "#a89984";
      ansi8 = "#928374";
      ansi9 = "#fb4934";
      ansi10 = "#b8bb26";
      ansi11 = "#fabd2f";
      ansi12 = "#83a598";
      ansi13 = "#d3869b";
      ansi14 = "#8ec07c";
      ansi15 = "#ebdbb2";
      gtkThemeName = "Gruvbox-Dark";
    };

    catppuccin-mocha = {
      bg = "#1e1e2e";
      bg1 = "#313244";
      bg2 = "#45475a";
      bg3 = "#585b70";
      bg4 = "#6c7086";
      fg0 = "#cdd6f4";
      fg1 = "#bac2de";
      fg2 = "#a6adc8";
      fg3 = "#7f849c";
      fg4 = "#6c7086";
      red = "#f38ba8";
      redAlt = "#eba0ac";
      green = "#a6e3a1";
      yellow = "#f9e2af";
      orange = "#fab387";
      accent = "#89b4fa";
      accent2 = "#cba6f7";
      aqua = "#94e2d5";
      teal = "#94e2d5";
      selectionBg = "#89b4fa";
      selectionFg = "#1e1e2e";
      ansi0 = "#45475a";
      ansi1 = "#f38ba8";
      ansi2 = "#a6e3a1";
      ansi3 = "#f9e2af";
      ansi4 = "#89b4fa";
      ansi5 = "#cba6f7";
      ansi6 = "#94e2d5";
      ansi7 = "#bac2de";
      ansi8 = "#585b70";
      ansi9 = "#f38ba8";
      ansi10 = "#a6e3a1";
      ansi11 = "#f9e2af";
      ansi12 = "#89b4fa";
      ansi13 = "#cba6f7";
      ansi14 = "#94e2d5";
      ansi15 = "#a6adc8";
      # Verified against the built catppuccin-gtk output dir name.
      gtkThemeName = "catppuccin-mocha-blue-standard";
    };


    # Near-black + ember, from https://github.com/darkmattertheme/darkmatter
    # (base16 slots + their terminal ANSI mapping; grays repeat by design).
    darkmatter = {
      bg = "#121113";
      bg1 = "#121212";
      bg2 = "#222222";
      bg3 = "#333333";
      bg4 = "#444444";
      fg0 = "#ffffff";
      fg1 = "#c1c1c1";
      fg2 = "#aaaaaa";
      fg3 = "#999999";
      fg4 = "#888888";
      red = "#5f8787";
      redAlt = "#e78a53";
      green = "#fbcb97";
      yellow = "#e78a53";
      orange = "#e78a53";
      accent = "#e78a53";
      accent2 = "#aaaaaa";
      aqua = "#5f8787";
      teal = "#e78a53";
      selectionBg = "#222222";
      selectionFg = "#000000";
      ansi0 = "#121113";
      ansi1 = "#5f8787";
      ansi2 = "#fbcb97";
      ansi3 = "#e78a53";
      ansi4 = "#888888";
      ansi5 = "#999999";
      ansi6 = "#aaaaaa";
      ansi7 = "#c1c1c1";
      ansi8 = "#333333";
      ansi9 = "#5f8787";
      ansi10 = "#fbcb97";
      ansi11 = "#e78a53";
      ansi12 = "#888888";
      ansi13 = "#999999";
      ansi14 = "#aaaaaa";
      ansi15 = "#c1c1c1";
      gtkThemeName = "Darkmatter";
    };

    # Dark slate + ochre from https://github.com/generalentropy/obsidian-ardoise
    # (.theme-dark palette: bg-page/bg-raised/text/ochre/blue/sage/rose + named colours).
    ardoise = {
      bg = "#2d343d";
      bg1 = "#293038";
      bg2 = "#353e48";
      bg3 = "#3c4651";
      bg4 = "#47515c";
      fg0 = "#e2ded6";
      fg1 = "#abb2b9";
      fg2 = "#8a939c";
      fg3 = "#78828c";
      fg4 = "#515b66";
      red = "#d68c8c";
      redAlt = "#e0aba6";
      green = "#a9c7a1";
      yellow = "#d9c48a";
      orange = "#d9a47e";
      accent = "#dbb57c";
      accent2 = "#a7c1de";
      aqua = "#92c1c0";
      teal = "#92c1c0";
      selectionBg = "#dbb57c";
      selectionFg = "#2d343d";
      ansi0 = "#22282f";
      ansi1 = "#d68c8c";
      ansi2 = "#a9c7a1";
      ansi3 = "#d9c48a";
      ansi4 = "#a7c1de";
      ansi5 = "#b4a9cf";
      ansi6 = "#92c1c0";
      ansi7 = "#abb2b9";
      ansi8 = "#47515c";
      ansi9 = "#e0aba6";
      ansi10 = "#c0d8b9";
      ansi11 = "#e7c796";
      ansi12 = "#9db7cf";
      ansi13 = "#d1a3bf";
      ansi14 = "#92c1c0";
      ansi15 = "#f2efe9";
      # No Ardoise GTK theme exists; neutral Adwaita-dark closest matches the slate.
      gtkThemeName = "Adwaita-dark";
    };

  };

  cfg = config.homeSetup.thein3rovert.theme;
  palette = presets.${cfg.preset};

  # Strip the leading "#" for Hyprland rgba() values.
  strip = hex: builtins.substring 1 6 hex;
  rgba = hex: "rgba(${strip hex}ff)";

  upstreamMochaBlueText = ''
[ColorScheme]
active_colors=  #ffcdd6f4,     #ff45475a, #ff585b70, #ff313244, #ff11111b, #ff181825, #ffcdd6f4,     #ffcdd6f4,  #ffcdd6f4,     #ff1e1e2e, #ff181825, #ff11111b, #ff89b4fa, #ff11111b,    #ff89b4fa,     #ffb4befe,   #ff181825, #ffffffff, #ff1e1e2e, #ffcdd6f4, #806c7086, #ff89b4fa
inactive_colors=#ff7f849c, #ff1e1e2e,     #ff45475a, #ff313244, #ff11111b, #ff181825, #ff7f849c, #ffcdd6f4,  #ff7f849c, #ff1e1e2e, #ff181825, #ff11111b, #ff313244,              #ff7f849c, #ff7f849c, #ff7f849c,   #ff181825, #ffffffff, #ff1e1e2e, #ffcdd6f4, #806c7086, #ff313244
disabled_colors=#ff6c7086, #ff313244, #ff45475a, #ff313244, #ff11111b, #ff181825, #ff6c7086, #ffcdd6f4,  #ff6c7086, #ff1e1e2e, #ff181825, #ff11111b, #ff181825,                #ff6c7086, #ffa9bcdb,   #ffc7cceb, #ff181825, #ffffffff, #ff1e1e2e, #ffcdd6f4, #806c7086, #ff181825
  '';

  # qt5ct/qt6ct colour schemes (format from https://github.com/catppuccin/qt5ct).
  # Catppuccin Mocha uses the upstream catppuccin-mocha-blue.conf verbatim
  # (MIT, Catppuccin Org); other presets generate the same 22-role format
  # from their palette.
  argb = hex: "#ff" + strip hex;
  joinColors = colors: lib.concatMapStringsSep ", " argb colors;

  qtctSchemeFor = p: ''
    [ColorScheme]
    active_colors=${joinColors [
      p.fg0 p.bg2 p.bg3 p.bg1 p.ansi0 p.ansi0 p.fg0 p.fg0 p.fg0 p.bg p.ansi0 p.ansi0
      p.accent p.ansi0 p.accent p.accent2 p.ansi0 "#ffffff" p.bg p.fg0
    ]}, #80${strip p.fg4}, ${argb p.accent}
    inactive_colors=${joinColors [
      p.fg1 p.bg p.bg2 p.bg1 p.ansi0 p.ansi0 p.fg1 p.fg0 p.fg1 p.bg p.ansi0 p.ansi0
      p.bg1 p.fg1 p.fg1 p.fg1 p.ansi0 "#ffffff" p.bg p.fg0
    ]}, #80${strip p.fg4}, ${argb p.bg1}
    disabled_colors=${joinColors [
      p.fg4 p.bg1 p.bg2 p.bg1 p.ansi0 p.ansi0 p.fg4 p.fg0 p.fg4 p.bg p.ansi0 p.ansi0
      p.ansi0 p.fg4 p.red p.accent2 p.ansi0 "#ffffff" p.bg p.fg0
    ]}, #80${strip p.fg4}, ${argb p.ansi0}
  '';

  qtctSchemeForName =
    name: p:
    if name == "catppuccin-mocha" then
      upstreamMochaBlueText
    else
      qtctSchemeFor p;


  # Neovim: generated palette/loader for the live (non-Nix-managed) NvChad-style
  # config at ~/.config/nvim. Tokyo Night/Gruvbox/Catppuccin use their upstream
  # plugins (installed via the live colorscheme.lua spec); Ardoise has no Neovim
  # plugin, so the generated apply_custom() lays down core highlight groups
  # directly from the palette. Overrides are applied on top of upstream schemes
  # so Normal/terminal colours always match the desktop palette exactly.
  nvimPaletteLuaFor = p: lib.concatMapStringsSep "\n" (
    n: "    ${n} = \"${p.${n}}\","
  ) [
    "bg" "bg1" "bg2" "bg3" "bg4" "fg0" "fg1" "fg2" "fg3" "fg4"
    "red" "redAlt" "green" "yellow" "orange" "accent" "accent2" "aqua" "teal"
    "ansi0"
  ];

  nvimAnsiLuaFor = p: lib.concatMapStringsSep ", " (
    i: "\"${p.${"ansi${toString i}"}}\""
  ) (lib.range 0 15);

  nvimThemeLuaFor = name: p: let palette = p; paletteLua = nvimPaletteLuaFor p; ansiLua = nvimAnsiLuaFor p; in ''
    -- Generated by Home Manager from theme preset "${name}" - do not edit.
    -- Loaded by ~/.config/nvim/init.lua (pcall-guarded) and lualine.
    local p = {
    ${paletteLua}
    }

    local ansi = { ${ansiLua} }

    local function hl(group, opts)
      vim.api.nvim_set_hl(0, group, opts)
    end

    local function apply_overrides()
      vim.o.background = "dark"
      hl("Normal", { fg = p.fg0, bg = p.bg })
      -- Unfocused windows match focused ones; stops a base scheme's NormalNC leaking through.
      hl("NormalNC", { link = "Normal" })
      -- Breadcrumb bar (dropbar); Neovim's built-in default is near-black.
      hl("WinBar", { fg = p.fg1, bg = p.bg })
      hl("WinBarNC", { fg = p.fg3, bg = p.bg })
      hl("NormalFloat", { fg = p.fg0, bg = p.bg1 })
      hl("FloatBorder", { fg = p.accent })
      hl("SignColumn", { fg = p.fg3, bg = p.bg })
      hl("FoldColumn", { fg = p.fg3, bg = p.bg })
      hl("Folded", { fg = p.fg2, bg = p.bg1 })
      hl("LineNr", { fg = p.fg4 })
      hl("CursorLineNr", { fg = p.accent, bold = true })
      hl("CursorLine", { bg = p.bg1 })
      hl("ColorColumn", { bg = p.bg1 })
      hl("Comment", { fg = p.fg3, italic = true })
      hl("String", { fg = p.green })
      hl("Number", { fg = p.orange })
      hl("Boolean", { fg = p.orange })
      hl("Function", { fg = p.accent })
      hl("Identifier", { fg = p.fg0 })
      hl("Keyword", { fg = p.accent2, italic = true })
      hl("Statement", { fg = p.accent2 })
      hl("Type", { fg = p.yellow })
      hl("Constant", { fg = p.orange })
      hl("PreProc", { fg = p.aqua })
      hl("Special", { fg = p.aqua })
      hl("Operator", { fg = p.aqua })
      hl("Error", { fg = p.red, bold = true })
      hl("ErrorMsg", { fg = p.red, bg = p.bg, bold = true })
      hl("Todo", { fg = p.bg, bg = p.accent, bold = true })
      hl("Visual", { bg = p.bg3 })
      hl("VisualNOS", { bg = p.bg3 })
      hl("Search", { fg = p.bg, bg = p.accent2 })
      hl("IncSearch", { fg = p.bg, bg = p.accent })
      hl("CurSearch", { fg = p.bg, bg = p.accent, bold = true })
      hl("Pmenu", { fg = p.fg0, bg = p.bg1 })
      hl("PmenuSel", { fg = p.bg, bg = p.accent, bold = true })
      hl("PmenuSbar", { bg = p.bg2 })
      hl("PmenuThumb", { bg = p.fg4 })
      hl("StatusLine", { fg = p.fg0, bg = p.bg1 })
      hl("StatusLineNC", { fg = p.fg3, bg = p.bg1 })
      hl("TabLine", { fg = p.fg2, bg = p.bg1 })
      hl("TabLineSel", { fg = p.bg, bg = p.accent, bold = true })
      hl("TabLineFill", { bg = p.bg1 })
      hl("WinSeparator", { fg = p.bg3 })
      hl("DiffAdd", { fg = p.green, bg = p.bg1 })
      hl("DiffChange", { fg = p.yellow, bg = p.bg1 })
      hl("DiffDelete", { fg = p.red, bg = p.bg1 })
      hl("DiagnosticError", { fg = p.red })
      hl("DiagnosticWarn", { fg = p.yellow })
      hl("DiagnosticInfo", { fg = p.accent })
      hl("DiagnosticHint", { fg = p.aqua })
      hl("GitSignsAdd", { fg = p.green })
      hl("GitSignsChange", { fg = p.accent })
      hl("GitSignsDelete", { fg = p.red })
      hl("MatchParen", { fg = p.accent, bold = true })
      -- Treesitter captures (fall back on the standard groups above)
      hl("@comment", { fg = p.fg3, italic = true })
      hl("@string", { fg = p.green })
      hl("@number", { fg = p.orange })
      hl("@boolean", { fg = p.orange })
      hl("@constant", { fg = p.orange })
      hl("@function", { fg = p.accent })
      hl("@keyword", { fg = p.accent2, italic = true })
      hl("@type", { fg = p.yellow })
      hl("@variable", { fg = p.fg0 })
      hl("@property", { fg = p.aqua })
      hl("@operator", { fg = p.aqua })
      hl("@punctuation.delimiter", { fg = p.fg2 })
      hl("@punctuation.bracket", { fg = p.fg2 })
      for i, c in ipairs(ansi) do
        vim.g["terminal_color_" .. (i - 1)] = c
      end
    end

    local function apply_custom()
      -- No upstream Ardoise Neovim plugin: this is the whole colorscheme.
      vim.cmd("hi clear")
      if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
      end
      vim.g.colors_name = "ardoise"
      apply_overrides()
    end

    local function load()
      local preset = "${cfg.preset}"
      local ok = false
      if preset == "tokyo-night" then
        ok = pcall(function()
          require("tokyonight").setup({ style = "night", transparent = false })
          vim.cmd("colorscheme tokyonight-night")
        end)
      elseif preset == "gruvbox-dark" or preset == "gruvbox-hard" then
        ok = pcall(function()
          require("gruvbox").setup({
            contrast = preset == "gruvbox-hard" and "hard" or "medium",
            transparent_mode = false,
          })
          vim.cmd("colorscheme gruvbox")
        end)
      elseif preset == "catppuccin-mocha" then
        ok = pcall(function()
          require("catppuccin").setup({ flavour = "mocha", transparent_background = false })
          vim.cmd("colorscheme catppuccin-mocha")
        end)
      elseif preset == "darkmatter" then
        ok = pcall(function()
          vim.cmd("colorscheme darkmatter")
        end)
      end
      if not ok then
        apply_custom()
      else
        apply_overrides()
      end
      -- Let plugins (bufferline etc.) rebuild their highlights from the final palette;
      -- apply_custom's "hi clear" wipes them and fires no ColorScheme event itself.
      vim.api.nvim_exec_autocmds("ColorScheme", { pattern = vim.g.colors_name or "" })
    end

    local lualine = {
      normal = {
        a = { bg = p.accent, fg = p.bg, gui = "bold" },
        b = { bg = p.bg, fg = p.fg0 },
        c = { bg = p.bg, fg = p.fg0 },
      },
      insert = {
        a = { bg = p.green, fg = p.bg, gui = "bold" },
        b = { bg = p.bg, fg = p.fg0 },
        c = { bg = p.bg, fg = p.fg0 },
      },
      visual = {
        a = { bg = p.accent2, fg = p.bg, gui = "bold" },
        b = { bg = p.bg, fg = p.fg0 },
        c = { bg = p.bg, fg = p.fg0 },
      },
      command = {
        a = { bg = p.yellow, fg = p.bg, gui = "bold" },
        b = { bg = p.bg, fg = p.fg0 },
        c = { bg = p.bg, fg = p.fg0 },
      },
      replace = {
        a = { bg = p.red, fg = p.bg, gui = "bold" },
        b = { bg = p.bg, fg = p.fg0 },
        c = { bg = p.bg, fg = p.fg0 },
      },
      inactive = {
        a = { bg = p.bg2, fg = p.fg2, gui = "bold" },
        b = { bg = p.bg2, fg = p.fg2 },
        c = { bg = p.bg2, fg = p.fg2 },
      },
    }

    return { palette = p, ansi = ansi, load = load, apply_custom = apply_custom, lualine = lualine }
  '';

  # Generated for the mutable (non-Nix-managed) live configs. One-time
  # wiring in those files:
  #   waybar/style.css : @import "colors.css"; (replaces @define-color block)
  #   rofi/config.rasi : @theme "~/.config/rofi/themes/current.rasi"
  #   hypr/hyprland.lua: local theme = dofile(.../hypr/theme.lua)  (border colours)

  # Kitty colour lines, included by the (structural-only) HM kitty.conf via
  # `include` pointing at the mutable theme-current.conf the switch script writes.
  kittyThemeFor = p: ''
    background ${p.bg}
    foreground ${p.fg0}
    selection_background ${p.selectionBg}
    selection_foreground ${p.selectionFg}
    cursor ${p.fg0}
    cursor_text_color ${p.bg}
    color0 ${p.ansi0}
    color8 ${p.ansi8}
    color1 ${p.ansi1}
    color9 ${p.ansi9}
    color2 ${p.ansi2}
    color10 ${p.ansi10}
    color3 ${p.ansi3}
    color11 ${p.ansi11}
    color4 ${p.ansi4}
    color12 ${p.ansi12}
    color5 ${p.ansi5}
    color13 ${p.ansi13}
    color6 ${p.ansi6}
    color14 ${p.ansi14}
    color7 ${p.ansi7}
    color15 ${p.ansi15}
    active_tab_foreground ${p.ansi0}
    active_tab_background ${p.accent}
    inactive_tab_foreground ${p.fg4}
    inactive_tab_background ${p.bg2}
    url_color ${p.teal}
  '';

  # Full dunstrc per preset (mirrors the settings in ../programs/dunst;
  # keep the two in sync). Dunst has no `include` directive, so the switch
  # script points the service at ~/.config/dunst/dunstrc-current instead.
  dunstThemeFor = p: ''
    [global]
    font = JetBrainsMono Nerd Font 10
    frame_color = "${p.accent}"
    separator_color = "${p.bg2}"
    corner_radius = 10
    background = "${p.bg}"
    foreground = "${p.fg0}"
    [urgency_low]
    background = "${p.bg}"
    foreground = "${p.fg1}"
    frame_color = "${p.fg3}"
    timeout = 5
    [urgency_normal]
    background = "${p.bg}"
    foreground = "${p.fg0}"
    frame_color = "${p.accent}"
    timeout = 5
    [urgency_critical]
    background = "${p.bg}"
    foreground = "${p.red}"
    frame_color = "${p.red}"
    timeout = 0
  '';

  waybarColorsFor = name: p: let palette = p;  in ''
    /* Generated by Home Manager from theme preset "${name}" - do not edit. */
    @define-color bg0 ${palette.bg};
    @define-color bg1 ${palette.bg1};
    @define-color bg2 ${palette.bg2};
    @define-color bg3 ${palette.bg3};
    @define-color bg4 ${palette.bg4};
    @define-color fg0 ${palette.fg0};
    @define-color fg1 ${palette.fg1};
    @define-color fg2 ${palette.fg2};
    @define-color fg3 ${palette.fg3};
    @define-color fg4 ${palette.fg4};
    @define-color gruvbox_red ${palette.red};
    @define-color gruvbox_green ${palette.green};
    @define-color gruvbox_yellow ${palette.yellow};
    @define-color gruvbox_blue ${palette.accent};
    @define-color gruvbox_purple ${palette.accent2};
    @define-color gruvbox_aqua ${palette.aqua};
    @define-color gruvbox_gray ${palette.bg4};
    @define-color gruvbox_orange ${palette.orange};
    @define-color bright_red ${palette.ansi9};
    @define-color bright_green ${palette.ansi10};
    @define-color bright_yellow ${palette.ansi11};
    @define-color bright_blue ${palette.ansi12};
    @define-color bright_purple ${palette.ansi13};
    @define-color bright_aqua ${palette.ansi14};
    @define-color bright_orange ${palette.orange};
  '';

  hyprColorsConfFor = name: p: let palette = p;  in ''
    # Generated by Home Manager from theme preset "${name}" - do not edit.
    $background = ${rgba palette.bg}
    $background1 = ${rgba palette.bg1}
    $background2 = ${rgba palette.bg2}
    $foreground = ${rgba palette.fg0}
    $accent = ${rgba palette.accent}
    $accent2 = ${rgba palette.accent2}
    $red = ${rgba palette.red}
    $green = ${rgba palette.green}
    $yellow = ${rgba palette.yellow}
    $orange = ${rgba palette.orange}
    $aqua = ${rgba palette.aqua}
  '';

  hyprThemeLuaFor = name: p: let palette = p;  in ''
    -- Generated by Home Manager from theme preset "${name}" - do not edit.
    return {
      bg = "${rgba palette.bg}",
      fg = "${rgba palette.fg0}",
      accent = "${rgba palette.accent}",
      accent2 = "${rgba palette.accent2}",
      red = "${rgba palette.red}",
      green = "${rgba palette.green}",
      yellow = "${rgba palette.yellow}",
      orange = "${rgba palette.orange}",
      aqua = "${rgba palette.aqua}",
    }
  '';

  # Templated from the live bibjaw_mini.rasi (values only; layout unchanged).
  rofiThemeFor = name: p: let palette = p;  in ''
    /* Generated by Home Manager from theme preset "${name}" - do not edit. */
    * {
        dark:${palette.bg};
        red:${palette.red};
        red-alt:${palette.redAlt};
        orange:${palette.orange};
        yellow: ${palette.yellow};
        blue:${palette.accent};
        green:${palette.green};
        aqua: ${palette.aqua};
        cream:${palette.fg0};
        grey:${palette.bg3};
        dark-grey:${palette.bg1};
        transparent:#00000000;
        highlight:underline bold ${palette.red};

        padding:0;
        margin:0;
        border:0;
        border-radius:0;
        spacing:0;
        vertical-align: 0.5;

        text-color: @cream;
        border-color:@blue;
        background-color:@transparent;

        font:"Roboto Condensed Bold 11";
    }

    configuration {
        display-drun: " Apps ";
        display-run: " Cmd: ";
        display-window: " Win : ";
    }

    window {
        width: 25%;
        location: center;
        background-color: @dark-grey;
        orientaion: horizontal;
    }

    mainbox {
        children: [inputbar, message,listview];
    }

    inputbar {
        margin: 8px 8px 3px 8px;
        background-color: @blue;
        children: [prompt,entry];
    }

    prompt {
        padding: 5px;
        margin: 2px;
        background-color: @dark-grey;
        text-color: @blue;
        font:"Roboto Condensed Bold 13";
    }

    entry {
        padding:5px;
        margin:2px;
        border-color:@grey;
        background-color:@dark-grey;
        text-color:@cream;
        font:"Roboto Condensed Bold 13";
    }

    listview {
        lines:10;
        padding:8px;
        border: 2px;
        margin:8px;
        background-color:@dark-grey;
        children:[element];
    }
    element {
        padding:2px;
    }

    element-text {
        size:1em;
        padding:4px;
        margin:0px;
        text-color:inherit;
    }

    element-icon{
        padding:4px;
        margin:1px;
        size:1em;
    }

    element selected {
        background-color: @blue;
        text-color: ${palette.bg};
    }

    element selected active {
        background-color: @aqua;
    }

    message {
        expand:true;
        background-color: @dark-grey;
        children: [textbox];
    }


    textbox {
        expand: true;
        padding:3px;
        background-color:@blue;
        text-color:@dark;
    }

    error-message {
        expand: true;
        border: 2px;
        padding:5px;
        background-color: @dark-grey;
        text-color:@dark;
    }
  '';
in
{
  options.homeSetup.thein3rovert.theme = {
    # Off by default so headless hosts (marcus, lexa) don't get theme-switch,
    # matugen and the per-preset files. The palette stays available either way.
    enable = lib.mkEnableOption "theme-switch tooling and per-preset theme files for thein3rovert";

    preset = lib.mkOption {
      type = lib.types.enum (builtins.attrNames presets);
      default = "tokyo-night";
      description = "Curated colour preset driving kitty, dunst, GTK/Qt, starship, fzf and the generated waybar/hypr/rofi palette files.";
    };

    palette = lib.mkOption {
      type = lib.types.attrs;
      readOnly = true;
      description = "Resolved palette for the selected preset (consumed by the other thein3rovert program modules).";
    };
  };

  config = lib.mkMerge [
  { homeSetup.thein3rovert.theme.palette = palette; }
  (lib.mkIf config.homeSetup.thein3rovert.theme.enable {
    # `theme-switch [preset]` cycles/switches the preset, rebuilds, and
    # refreshes running apps. Bound to SUPER+SHIFT+T in the live Hyprland
    # config (opens it in a terminal so the sudo prompt is visible).
    home.packages = [
      pkgs.matugen
      pkgs.libnotify
      (pkgs.writeShellApplication {
        name = "theme-switch";
        text = builtins.readFile ./theme-switch.sh;
      })
    ];

    # Per-preset palette files for ALL presets. The mutable "current" files
    # the apps actually read (waybar/colors.css, kitty/theme-current.conf,
    # hypr/theme-name.txt, rofi current.rasi, qt{5,6}ct.conf,
    # nvim theme-preset.lua, dunst dunstrc-current) are written by the
    # theme-switch script, so instant switching needs no rebuild.
    xdg.configFile =
      (lib.mapAttrs' (
        name: p: lib.nameValuePair "waybar/colors-${name}.css" { text = waybarColorsFor name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "hypr/theme-${name}.lua" { text = hyprThemeLuaFor name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "hypr/colors-${name}.conf" { text = hyprColorsConfFor name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "rofi/themes/${name}.rasi" { text = rofiThemeFor name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "qt5ct/colors/${name}.conf" { text = qtctSchemeForName name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "qt6ct/colors/${name}.conf" { text = qtctSchemeForName name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "nvim/lua/configs/theme-preset-${name}.lua" { text = nvimThemeLuaFor name p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "kitty/theme-${name}.conf" { text = kittyThemeFor p; }
      ) presets)
      // (lib.mapAttrs' (
        name: p: lib.nameValuePair "dunst/dunstrc-${name}" { text = dunstThemeFor p; }
      ) presets)
      // {
        # Matugen (theme-switch --wallpaper): config + templates render to the
        # same mutable current files the instant preset switch writes.
        "matugen/templates/waybar.css".source = ./matugen/waybar.css;
        "matugen/templates/kitty.conf".source = ./matugen/kitty.conf;
        "matugen/templates/hypr.lua".source = ./matugen/hypr.lua;
        "matugen/templates/rofi.rasi".source = ./matugen/rofi.rasi;
        "matugen/templates/qt.conf".source = ./matugen/qt.conf;
        "matugen/templates/dunst.conf".source = ./matugen/dunst.conf;
        "matugen/templates/nvim.lua".source = ./matugen/nvim.lua;
        "matugen/config.toml".text = ''
          [config]
          caching = false
          prefer = "saturation"
          fallback_color = "#7aa2f7"

          [templates.waybar]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/waybar.css"
          output_path = "${config.home.homeDirectory}/.config/waybar/colors.css"

          [templates.kitty]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/kitty.conf"
          output_path = "${config.home.homeDirectory}/.config/kitty/theme-current.conf"

          [templates.hypr]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/hypr.lua"
          output_path = "${config.home.homeDirectory}/.config/hypr/theme-matugen.lua"

          [templates.rofi]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/rofi.rasi"
          output_path = "${config.home.homeDirectory}/.config/rofi/themes/current.rasi"

          [templates.qt5]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/qt.conf"
          output_path = "${config.home.homeDirectory}/.config/qt5ct/colors/matugen.conf"

          [templates.qt6]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/qt.conf"
          output_path = "${config.home.homeDirectory}/.config/qt6ct/colors/matugen.conf"

          [templates.dunst]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/dunst.conf"
          output_path = "${config.home.homeDirectory}/.config/dunst/dunstrc-matugen"

          [templates.nvim]
          input_path = "${config.home.homeDirectory}/.config/matugen/templates/nvim.lua"
          output_path = "${config.home.homeDirectory}/.config/nvim/lua/configs/theme-preset.lua"
        '';
      };

  })
  ];
}
