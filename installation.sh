#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
# MOST RACIST RICE V2
# Portable rice installer - configuration only
# ============================================================

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
FONT_DIR="$HOME/.local/share/fonts/Most-Racist-Rice"

log()  { printf '\n[INFO] %s\n' "$*"; }
warn() { printf '\n[WARN] %s\n' "$*" >&2; }
die()  { printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$EUID" -eq 0 ]] && die "Do not run this installer as root."

printf '\n========================================\n'
printf '       MOST RACIST RICE V2\n'
printf '========================================\n\n'
printf 'Which environment do you want to configure?\n\n'
printf '  [1] Hyprland\n'
printf '  [2] Mango WM\n'
printf '  [3] Both environments\n'
printf '  [0] Quit\n\n'

read -r -p "Your choice: " choice

case "$choice" in
    1) ENVIRONMENT="hyprland" ;;
    2) ENVIRONMENT="mango" ;;
    3) ENVIRONMENT="both" ;;
    0) exit 0 ;;
    *) die "Invalid choice." ;;
esac

copy_config() {
    local source="$1"
    local destination="$2"

    if [[ ! -d "$source" ]]; then
        warn "Directory not found: $source"
        return 0
    fi

    mkdir -p "$destination"
    cp -an "$source/." "$destination/"
    log "Copied $source -> $destination"
}

log "Configuring: $ENVIRONMENT"

case "$ENVIRONMENT" in
    hyprland)
        copy_config "$ROOT_DIR/hypr" "$CONFIG_DIR/hypr"
        ;;
    mango)
        copy_config "$ROOT_DIR/mango" "$CONFIG_DIR/mango"
        ;;
    both)
        copy_config "$ROOT_DIR/hypr" "$CONFIG_DIR/hypr"
        copy_config "$ROOT_DIR/mango" "$CONFIG_DIR/mango"
        ;;
esac

# Shared configurations
for directory in waybar kitty fuzzel fastfetch cava gtk-3.0 gtk-4.0 nvim; do
    copy_config "$ROOT_DIR/$directory" "$CONFIG_DIR/$directory"
done

# Wallpapers: copy all files without overwriting existing ones.
log "Installing wallpapers..."
WALLPAPER_SOURCE="$ROOT_DIR/wallpaper"
WALLPAPER_DEST="$CONFIG_DIR/wallpaper"

if [[ -d "$WALLPAPER_SOURCE" ]]; then
    mkdir -p "$WALLPAPER_DEST"
    cp -an "$WALLPAPER_SOURCE/." "$WALLPAPER_DEST/"
    log "Wallpapers copied to $WALLPAPER_DEST"
else
    warn "Wallpaper directory not found."
fi

# Custom Waybar fonts
log "Installing custom fonts..."
mkdir -p "$FONT_DIR"

for font in Waycat.ttf Skulltype.ttf; do
    FONT_SOURCE="$ROOT_DIR/waybar/scripts/fonts/$font"

    if [[ -f "$FONT_SOURCE" ]]; then
        install -m 644 "$FONT_SOURCE" "$FONT_DIR/$font"
        log "Installed $font"
    else
        warn "Font not found: $font"
    fi
done

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$FONT_DIR"
else
    warn "fc-cache unavailable; font cache was not refreshed."
fi

printf '\n========================================\n'
printf ' Rice configuration copied successfully.\n'
printf '========================================\n\n'
printf 'Environment: %s\n' "$ENVIRONMENT"
printf 'Configuration directory: %s\n' "$CONFIG_DIR"
printf '\nExisting files were preserved.\n'
printf 'No system packages were installed.\n'
printf 'No Spotify or OpenRGB was installed.\n'
