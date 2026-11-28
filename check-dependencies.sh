#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
missing=0
environment=""

printf "
========================================
"
printf "       DEPENDENCY CHECKER
"
printf "========================================

"
printf "Which environment do you want to check?

"
printf "  [1] Hyprland
"
printf "  [2] Mango WM
"
printf "  [3] Both environments
"
printf "  [0] Quit

"

read -r -p "Your choice: " choice

case "$choice" in
    1) environment="hyprland" ;;
    2) environment="mango" ;;
    3) environment="both" ;;
    0) exit 0 ;;
    *) echo "Invalid choice."; exit 1 ;;
esac

check() {
    local label="$1"
    shift
    for app in "$@"; do
        if ! command -v "$app" >/dev/null 2>&1; then
            printf "[MISSING] %s (%s)
" "$app" "$label"
            missing=1
        fi
    done
}

check_any() {
    local label="$1"
    shift
    local found=0
    for app in "$@"; do
        if command -v "$app" >/dev/null 2>&1; then
            found=1
            break
        fi
    done
    if [ "$found" -eq 0 ]; then
        printf "[MISSING] %s
" "$label"
        missing=1
    fi
}

check_font() {
    local font="$1"
    if ! command -v fc-list >/dev/null 2>&1 || ! fc-list : family 2>/dev/null | grep -qi "$font"; then
        printf "[MISSING] Font: %s
" "$font"
        missing=1
    fi
}

check_theme() {
    local theme="$1"
    if [ ! -d "/usr/share/themes/$theme" ] && [ ! -d "$HOME/.local/share/themes/$theme" ]; then
        printf "[MISSING] GTK theme: %s
" "$theme"
        missing=1
    fi
}

check_icon_theme() {
    local theme="$1"
    if [ ! -d "/usr/share/icons/$theme" ] && [ ! -d "$HOME/.local/share/icons/$theme" ]; then
        printf "[MISSING] Icon theme: %s
" "$theme"
        missing=1
    fi
}

echo
echo "===== COMMON DEPENDENCIES ====="
check "terminal and shell" kitty fish
check "bar and launcher" waybar fuzzel
check "file manager" dolphin
check "text editor" nvim
check "wallpaper" swaybg
check "audio" pipewire wireplumber wpctl pamixer playerctl
check "screenshots" grim slurp satty
check "system tools" bash git awk pkill
check "Wayland portal" xdg-desktop-portal
check "font tools" fc-list fc-cache
check_font "JetBrains"
check_theme "Breeze-Dark"
check_icon_theme "Adwaita"

echo
echo "===== SELECTED ENVIRONMENT ====="

if [ "$environment" = "hyprland" ] || [ "$environment" = "both" ]; then
    echo "--- Hyprland ---"
    check_any "Hyprland compositor" Hyprland hyprland
    check "Hyprland session" hyprlock hyprctl
    check_any "Hyprland portal" xdg-desktop-portal-hyprland
fi

if [ "$environment" = "mango" ] || [ "$environment" = "both" ]; then
    echo "--- Mango WM ---"
    check_any "Mango compositor" mango mangowm
    check_any "Mango Wayland portal" xdg-desktop-portal-wlr xdg-desktop-portal-hyprland
    check "Mango screenshot tool" flameshot
fi

echo
echo "===== PROJECT RESOURCES ====="
for file in     wallpaper/aes.jpg     wallpaper/starwars.png     waybar/scripts/catloop.sh     waybar/scripts/fonts/Waycat.ttf     waybar/scripts/fonts/Skulltype.ttf
do
    if [ ! -f "$ROOT_DIR/$file" ]; then
        printf "[MISSING] Project file: %s
" "$file"
        missing=1
    fi
done

echo
echo "===== OPTIONAL APPLICATIONS ====="
for app in librewolf fastfetch cava; do
    if ! command -v "$app" >/dev/null 2>&1; then
        printf "[OPTIONAL] %s is not installed
" "$app"
    fi
done

echo
echo "===== RESULT ====="
if [ "$missing" -eq 0 ]; then
    echo "All checked dependencies and project resources are present."
else
    echo "Some required dependencies or project resources are missing."
fi
echo "No packages were installed or modified."
