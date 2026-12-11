#!/usr/bin/env bash
# Switch the curated desktop theme preset.
# Usage:
#   theme-switch                  # instant: cycle preset, no rebuild
#   theme-switch <preset>         # instant: switch to named preset
#   theme-switch --rebuild [preset]
#                                 # also run nixos-rebuild (needed for
#                                 # package-level changes / first setup)
#   theme-switch --print-next     # show current -> next, change nothing
#   theme-switch --wallpaper [IMG]
#                                 # Matugen: re-theme from a wallpaper
#                                 # (prompts for path if IMG omitted)
#   theme-switch --dry-run        # show the plan, change nothing
#
# Instant mode copies the per-preset palette files Home Manager generated
# (waybar/colors-<preset>.css etc.) over the mutable "current" files the
# apps read, flips the GTK theme via gsettings, and reloads the apps.
# It also updates theme.preset in the host config so the next rebuild's
# default matches. Requires one normal rebuild after this script changes
# so the per-preset files exist.
set -euo pipefail

REPO="$HOME/nixos-config"
HOSTFILE="$REPO/hosts/nixos/home.nix"
CFG="$HOME/.config"
PRESETS=(tokyo-night gruvbox-dark gruvbox-hard catppuccin-mocha darkmatter ardoise)

current="$(grep -oP 'theme\.preset = "\K[^"]+' "$HOSTFILE" | head -1)"
if [[ -z "$current" ]]; then
  echo "theme-switch: no theme.preset found in $HOSTFILE" >&2
  exit 1
fi

next_preset() {
  local i
  for i in "${!PRESETS[@]}"; do
    if [[ "${PRESETS[$i]}" == "$1" ]]; then
      echo "${PRESETS[$(( (i + 1) % ${#PRESETS[@]} ))]}"
      return
    fi
  done
  echo "theme-switch: unknown preset '$1' (known: ${PRESETS[*]})" >&2
  return 1
}

valid_preset() {
  local p
  for p in "${PRESETS[@]}"; do [[ "$p" == "$1" ]] && return 0; done
  return 1
}

gtk_theme_name() {
  case "$1" in
    tokyo-night) echo "Tokyonight-Dark" ;;
    gruvbox-dark|gruvbox-hard) echo "Gruvbox-Dark" ;;
    catppuccin-mocha) echo "catppuccin-mocha-blue-standard" ;;
    darkmatter) echo "Darkmatter" ;;
    ardoise) echo "Adwaita-dark" ;;
  esac
}

preset_label() {
  case "$1" in
    tokyo-night) echo "Tokyo Night" ;;
    gruvbox-dark) echo "Gruvbox Dark" ;;
    gruvbox-hard) echo "Gruvbox Hard" ;;
    catppuccin-mocha) echo "Catppuccin Mocha" ;;
    darkmatter) echo "Darkmatter" ;;
    ardoise) echo "Ardoise" ;;
    matugen) echo "Matugen (wallpaper)" ;;
    *) echo "$1" ;;
  esac
}

reload_apps() {
  local msg="${1:-Theme switched}"
  hyprctl reload >/dev/null 2>&1 || true
  # Restart waybar instead of SIGUSR2: this build's reset does not re-read
  # @import-ed CSS (colors.css stays stale). Kill by comm (.waybar-wrapped;
  # pgrep -x waybar never matches) and relaunch via Hyprland dispatch so it
  # inherits the session env and survives this terminal closing. The
  # hyprctl reload above may have re-run autostart, so kill AFTER it.
  pkill -x '.waybar-wrapped' 2>/dev/null || pkill -f '^waybar$' 2>/dev/null || true
  sleep 0.5
  hyprctl dispatch 'hl.dsp.exec_cmd("waybar")' >/dev/null 2>&1 || \
    setsid -f waybar >/tmp/waybar.log 2>&1 </dev/null || true
  pkill -SIGUSR1 -x kitty 2>/dev/null || true
  systemctl --user restart dunst 2>/dev/null || true
  # Dunst may need a moment to re-claim the bus after restart; retry briefly.
  for _ in 1 2 3 4 5; do
    if notify-send -a Theme -t 3000 "Theme changed" "$msg" 2>/dev/null; then
      break
    fi
    sleep 0.4
  done
}

detect_wallpaper() {
  # Prefer the rotation directory: set-random-wallpaper.sh moves the new
  # file there synchronously, while `awww query` can lag the daemon right
  # after a change (the old wallpaper would be detected and re-themed).
  # This matches how start.sh picks the wallpaper at startup.
  local dirfile=""
  dirfile="$(find "$HOME/.config/hypr/external/swww/current-wallpaper" -maxdepth 1 -type f \
    \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' \) -print -quit 2>/dev/null)"
  if [[ -n "$dirfile" && -f "$dirfile" ]]; then
    echo "$dirfile"
    return
  fi
  timeout 10 awww query 2>/dev/null | grep -oP 'currently displaying: image: \K\S+' | head -1
}

apply_wallpaper() {
  local img="${1:-}"
  if [[ -z "$img" ]]; then
    img="$(detect_wallpaper)"
  fi
  if [[ -z "$img" ]]; then
    read -rp "Wallpaper path: " img
  fi
  img="${img/#\~/$HOME}"
  if [[ ! -f "$img" ]]; then
    echo "theme-switch: wallpaper not found: $img" >&2
    exit 1
  fi
  if [[ $dry_run -eq 1 ]]; then
    echo "dry run: matugen image \"$img\" -c $CFG/matugen/config.toml --prefer saturation --mode dark"
    echo "dry run: then hypr theme-name=matugen, qt confs -> matugen.conf, dunstrc-current -> dunstrc-matugen, reload apps"
    exit 0
  fi
  if [[ ! -f "$CFG/matugen/config.toml" ]]; then
    echo "theme-switch: matugen config missing - run a normal rebuild once first." >&2
    exit 1
  fi
  # Currents copied from the Nix store may be read-only (444); matugen
  # refuses to write those. Make them writable first.
  for f in "$CFG/waybar/colors.css" "$CFG/kitty/theme-current.conf" \
    "$CFG/rofi/themes/current.rasi" "$CFG/nvim/lua/configs/theme-preset.lua"; do
    [[ -e "$f" ]] && chmod u+w "$f" 2>/dev/null || true
  done
  echo "theme-switch: generating theme from $img ..."
  matugen image "$img" -c "$CFG/matugen/config.toml" --prefer saturation --mode dark
  printf '%s' "matugen" > "$CFG/hypr/theme-name.txt"
  for qt in qt5ct qt6ct; do
    mkdir -p "$CFG/$qt"
    cat > "$CFG/$qt/$qt.conf" <<EOF
[Appearance]
color_scheme_path=$CFG/$qt/colors/matugen.conf
custom_palette=true
style=Darkly
EOF
  done
  ln -sfT "$CFG/dunst/dunstrc-matugen" "$CFG/dunst/dunstrc-current"
  reload_apps "Matugen — $(basename "$img")"
  echo "theme-switch: done (matugen)"
}

apply_gtk4() {
  local gtkname themedirdir
  gtkname="$(gtk_theme_name "$1")"
  themedirdir="$(find /etc/profiles/per-user/"$(id -un)"/share/themes \
    "$HOME/.local/state/nix/profiles/home-manager/home-path/share/themes" \
    -maxdepth 1 -name "$gtkname" 2>/dev/null | head -1 || true)"
  if [[ -n "$themedirdir" && -f "$themedirdir/gtk-4.0/gtk.css" ]]; then
    mkdir -p "$CFG/gtk-4.0"
    rm -f "$CFG/gtk-4.0/gtk.css"
    printf '@import url("file://%s/gtk-4.0/gtk.css");\n' "$themedirdir" > "$CFG/gtk-4.0/gtk.css"
    if [[ -d "$themedirdir/gtk-4.0/assets" ]]; then
      rm -f "$CFG/gtk-4.0/assets"
      ln -s "$themedirdir/gtk-4.0/assets" "$CFG/gtk-4.0/assets"
    fi
  fi
}

mode="instant"
target=""
dry_run=0
wallpaper_img=""
prev=""
for arg in "$@"; do
  if [[ "$prev" == "--wallpaper" ]]; then
    wallpaper_img="$arg"
    prev=""
    continue
  fi
  case "$arg" in
    --print-next)
      echo "$current -> $(next_preset "$current")"
      exit 0
      ;;
    --dry-run) dry_run=1 ;;
    --rebuild) mode="rebuild" ;;
    --wallpaper)
      mode="wallpaper"
      prev="--wallpaper"
      ;;
    *)
      if ! valid_preset "$arg"; then
        echo "theme-switch: unknown preset '$arg' (known: ${PRESETS[*]})" >&2
        exit 1
      fi
      target="$arg"
      ;;
  esac
done

if [[ "$mode" == "wallpaper" ]]; then
  apply_wallpaper "$wallpaper_img"
  exit 0
fi
[[ -z "$target" ]] && target="$(next_preset "$current")"

echo "theme-switch: $current -> $target (mode: $mode)"

# src:dest pairs for the mutable current files
COPIES=(
  "$CFG/waybar/colors-$target.css:$CFG/waybar/colors.css"
  "$CFG/kitty/theme-$target.conf:$CFG/kitty/theme-current.conf"
  "$CFG/nvim/lua/configs/theme-preset-$target.lua:$CFG/nvim/lua/configs/theme-preset.lua"
  "$CFG/rofi/themes/$target.rasi:$CFG/rofi/themes/current.rasi"
)
EXTRA_SOURCES=(
  "$CFG/hypr/theme-$target.lua"
  "$CFG/qt6ct/colors/$target.conf"
  "$CFG/dunst/dunstrc-$target"
)

if [[ $dry_run -eq 1 ]]; then
  echo "dry run plan:"
  for pair in "${COPIES[@]}"; do echo "  cp ${pair%%:*} -> ${pair##*:}"; done
  echo "  write $CFG/hypr/theme-name.txt = $target"
  echo "  point qt5ct/qt6ct color_scheme_path at colors/$target.conf"
  echo "  ln -sfT $CFG/dunst/dunstrc-$target $CFG/dunst/dunstrc-current"
  echo "  gsettings gtk-theme = $(gtk_theme_name "$target")"
  echo "  sed theme.preset in $HOSTFILE"
  [[ "$mode" == "rebuild" ]] && echo "  sudo nixos-rebuild switch --flake $REPO#nixos"
  exit 0
fi

missing=0
for pair in "${COPIES[@]}"; do
  [[ -f "${pair%%:*}" ]] || { echo "theme-switch: missing ${pair%%:*}"; missing=1; }
done
for src in "${EXTRA_SOURCES[@]}"; do
  [[ -f "$src" ]] || { echo "theme-switch: missing $src"; missing=1; }
done
if [[ $missing -eq 1 ]]; then
  echo "theme-switch: per-preset files not generated yet - run a normal rebuild once (or use --rebuild), then switch instantly." >&2
  exit 1
fi

# Keep the Nix default in sync so a later rebuild doesn't revert the theme.
sed -i -E "s/theme\.preset = \"[^\"]+\"/theme.preset = \"$target\"/" "$HOSTFILE"
cd "$REPO"
git add hosts/nixos/home.nix modules/home/thein3rovert/theme \
  modules/home/thein3rovert/programs modules/home/programs/fzf 2>/dev/null || true

if [[ "$mode" == "rebuild" ]]; then
  echo "theme-switch: rebuilding (sudo password may be prompted)..."
  sudo nixos-rebuild switch --flake "$REPO#nixos"
fi

# Instant layer: point every app at the new preset's files and reload.
for pair in "${COPIES[@]}"; do
  src="${pair%%:*}"; dest="${pair##*:}"
  mkdir -p "$(dirname "$dest")"
  rm -f "$dest"
  cp "$src" "$dest"
  chmod u+w "$dest" || true
done

printf '%s' "$target" > "$CFG/hypr/theme-name.txt"

for qt in qt5ct qt6ct; do
  mkdir -p "$CFG/$qt"
  cat > "$CFG/$qt/$qt.conf" <<EOF
[Appearance]
color_scheme_path=$CFG/$qt/colors/$target.conf
custom_palette=true
style=Darkly
EOF
done

ln -sfT "$CFG/dunst/dunstrc-$target" "$CFG/dunst/dunstrc-current"

apply_gtk4 "$target"
gsettings set org.gnome.desktop.interface gtk-theme "$(gtk_theme_name "$target")" 2>/dev/null || true

reload_apps "$(preset_label "$target")"

echo "theme-switch: done ($target)"
