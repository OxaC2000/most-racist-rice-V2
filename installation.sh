
#!/usr/bin/env bash
set -Eeuo pipefail

# ============================================================
# MOST RACIST RICE V2 - INSTALLER
# Installs Hyprland + Mango and their rice dependencies.
# Supported: Arch Linux derivatives and Fedora.
# Does NOT overwrite user configuration files.
# ============================================================

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

log()  { printf '\n[INFO] %s\n' "$*"; }
warn() { printf '\n[WARN] %s\n' "$*" >&2; }
die()  { printf '\n[ERROR] %s\n' "$*" >&2; exit 1; }

[[ "$EUID" -eq 0 ]] && die "Do not run this script as root. Run it as your normal user."

if ! command -v sudo >/dev/null 2>&1; then
    die "sudo is required."
fi

if [[ ! -r /etc/os-release ]]; then
    die "Cannot identify this Linux distribution."
fi

source /etc/os-release

DISTRO="${ID:-unknown}"
ID_LIKE="${ID_LIKE:-}"

log "Detected distribution: $PRETTY_NAME"
log "This installer will install software, not replace your configuration."

printf '\nThis will install both Hyprland and Mango.\n'
printf 'Continue? [y/N] '
read -r answer
[[ "$answer" =~ ^[Yy]$ ]] || exit 0

case "$DISTRO $ID_LIKE" in

    *arch*)
        log "Installing packages for Arch Linux..."

        sudo pacman -Syu --needed \
            hyprland hyprlock mangowm ly \
            kitty fish waybar fuzzel dolphin swaybg \
            grim slurp satty pamixer playerctl pavucontrol \
            flameshot neovim fastfetch cava rofi \
            pipewire wireplumber \
            xdg-desktop-portal \
            xdg-desktop-portal-hyprland \
            xdg-desktop-portal-wlr \
            ttf-jetbrains-mono-nerd \
            breeze breeze-gtk breeze-icons adwaita-icon-theme \
            git ripgrep fd bc flatpak

        ;;

    fedora)
        log "Adding the Terra repository for Mango..."
        sudo dnf install -y \
            --nogpgcheck \
            --repofrompath "terra,https://repos.fyralabs.com/terra\$releasever" \
            terra-release

        log "Installing packages for Fedora..."

        sudo dnf install -y \
            hyprland hyprlock mangowm ly \
            kitty fish waybar fuzzel dolphin swaybg \
            grim slurp satty pamixer playerctl pavucontrol \
            flameshot neovim fastfetch cava rofi \
            pipewire wireplumber \
            xdg-desktop-portal \
            xdg-desktop-portal-hyprland \
            xdg-desktop-portal-wlr \
            jetbrains-mono-fonts-all \
            breeze-gtk breeze-icon-theme adwaita-icon-theme \
            git ripgrep fd-find bc flatpak

        ;;

    *)
        die "Unsupported distribution: $PRETTY_NAME

Currently supported:
  - Arch Linux and compatible derivatives
  - Fedora

No packages have been installed by this script."
        ;;
esac

# ------------------------------------------------------------
# Custom Waybar fonts
# ------------------------------------------------------------

log "Installing the rice's custom fonts..."

FONT_DIR="$HOME/.local/share/fonts/Most-Racist-Rice"
mkdir -p "$FONT_DIR"

for font in Waycat.ttf Skulltype.ttf; do
    FONT_SOURCE="$ROOT_DIR/waybar/scripts/fonts/$font"

    if [[ -f "$FONT_SOURCE" ]]; then
        install -m 644 "$FONT_SOURCE" "$FONT_DIR/$font"
        log "Installed $font"
    else
        warn "$font was not found in the repository."
    fi
done

if command -v fc-cache >/dev/null 2>&1; then
    fc-cache -f "$FONT_DIR"
fi

# ------------------------------------------------------------
# LibreWolf through Flatpak
# ------------------------------------------------------------

if command -v flatpak >/dev/null 2>&1; then
    log "Setting up Flathub and LibreWolf..."

    flatpak remote-add --user --if-not-exists \
        flathub https://flathub.org/repo/flathub.flatpakrepo

    flatpak install --user -y flathub \
        io.gitlab.librewolf-community
else
    warn "Flatpak unavailable: LibreWolf was not installed."
fi

# ------------------------------------------------------------
# Wallpapers
# ------------------------------------------------------------

log "Installing all rice wallpapers..."

WALLPAPER_SOURCE="$ROOT_DIR/wallpaper"
WALLPAPER_DEST="$HOME/.config/wallpaper"

if [[ -d "$WALLPAPER_SOURCE" ]]; then
    mkdir -p "$WALLPAPER_DEST"
    cp -a "$WALLPAPER_SOURCE/." "$WALLPAPER_DEST/"
    log "All wallpapers installed in $WALLPAPER_DEST"
else
    warn "Wallpaper directory not found in repository."
fi

# ------------------------------------------------------------
# Finish
# ------------------------------------------------------------

printf '\n============================================\n'
printf ' Installation process completed.\n'
printf '============================================\n'

printf '\nInstalled environments:\n'
printf ' - Hyprland\n'
printf ' - Mango\n'
printf ' - Ly (login manager, not enabled automatically)\n'

printf '\nImportant:\n'
printf ' - No existing configuration was overwritten.\n'
printf ' - Ly has not been enabled.\n'
printf ' - Monitor settings still need to be adapted.\n'
printf ' - Configuration deployment is a separate step.\n'
printf ' - No Spotify or OpenRGB is installed.\n'
