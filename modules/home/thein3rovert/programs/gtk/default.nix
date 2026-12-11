{
  config,
  lib,
  pkgs,
  ...
}:
let
  theme = config.homeSetup.thein3rovert.theme;
  palette = theme.palette;


  # Darkmatter GTK theme (https://github.com/darkmattertheme/gtk3) - prebuilt
  # CSS/assets, modelled on its src/install.sh (Darkmatter variant only).
  darkmatterGtk = pkgs.stdenvNoCC.mkDerivation {
    pname = "darkmatter-gtk-theme";
    version = "8786055f43a1908d2499c2cccb264c02d46e39ec";
    src = pkgs.fetchFromGitHub {
      owner = "darkmattertheme";
      repo = "gtk3";
      rev = "8786055f43a1908d2499c2cccb264c02d46e39ec";
      hash = "sha256-XL4ArSu/oq9/jguDAFuxy8Luq8XoNHYJPCF09gwPSUc=";
    };
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      themeDir=$out/share/themes/Darkmatter
      mkdir -p $themeDir/gtk-3.0 $themeDir/gtk-4.0 $themeDir/assets $themeDir/xfwm4
      cp index.theme $themeDir/index.theme
      cp assets/*.png $themeDir/assets/
      cp gtk-3.0/gtk.css gtk-3.0/gtk-dark.css $themeDir/gtk-3.0/
      cp gtk-4.0/gtk.css gtk-4.0/gtk-dark.css $themeDir/gtk-4.0/
      for f in xfwm4/*; do [ -f "$f" ] && cp "$f" $themeDir/xfwm4/; done
      runHook postInstall
    '';
  };


  # catppuccin-gtk workaround: its build-time Python deps are broken on the
  # default Python 3.14 (catppuccin python pkg import-check crashes on new
  # matplotlib; gtk build.py argparse BooleanOptionalAction rejects `type=`).
  # Build it with Python 3.13 and skip the catppuccin pkg checks (only its
  # palette data is used). Remove when upstream/nixpkgs fixes land.
  catppuccinGtk = pkgs.catppuccin-gtk.override {
    variant = "mocha";
    accents = [ "blue" ];
    size = "standard";
    python3 = pkgs.python313.override {
      packageOverrides = self: super: {
        catppuccin = super.catppuccin.overridePythonAttrs (_: {
          pythonImportsCheck = [ ];
          doCheck = false;
        });
      };
    };
  };

  # GTK theme package per preset (name comes from the palette).
  gtkPackages = {
    tokyo-night = pkgs.tokyonight-gtk-theme;
    gruvbox-dark = pkgs.gruvbox-gtk-theme;
    gruvbox-hard = pkgs.gruvbox-gtk-theme;
    catppuccin-mocha = catppuccinGtk;
    darkmatter = darkmatterGtk;
    ardoise = pkgs.gnome-themes-extra;
  };
in
{
  options.homeSetup.thein3rovert.programs.gtk.enable =
    lib.mkEnableOption "GTK theme (from theme preset) for main user thein3rovert";

  config = lib.mkIf config.homeSetup.thein3rovert.programs.gtk.enable {
    gtk = {
      enable = true;
      theme = {
        package = gtkPackages.${theme.preset};
        name = palette.gtkThemeName;
      };
      gtk4.theme = null;
      # NOTE: gtk4.theme intentionally null. HM's generated
      # ~/.config/gtk-4.0/gtk.css wrapper is baked at rebuild time, which
      # blocks instant switching for libadwaita apps (Nautilus). The
      # theme-switch script owns gtk-4.0/gtk.css + assets instead and
      # rewrites the wrapper import per preset at runtime.
    };

    # Qt apps (e.g. Dolphin, qBittorrent) follow via qt5ct/qt6ct: the
    # colour scheme file is generated from the preset palette in
    # ../theme (upstream catppuccin-mocha-blue.conf for Catppuccin Mocha,
    # format from https://github.com/catppuccin/qt5ct), widget style Darkly
    # as recommended by Catppuccin. qtct packages are auto-installed by HM.
    qt = {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "Darkly";
    };
    # All presets' GTK packages installed so theme-switch can flip the
    # GTK theme at runtime via gsettings without a rebuild.
    home.packages = [
      pkgs.darkly
      pkgs.tokyonight-gtk-theme
      pkgs.gruvbox-gtk-theme
      catppuccinGtk
      pkgs.gnome-themes-extra
      darkmatterGtk
    ];
  };
}
