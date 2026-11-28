#!/usr/bin/env bash
set -u

missing=0

check() {
    label=$1
    shift
    for app in "$@"; do
        if ! command -v "$app" >/dev/null 2>&1; then
            printf "[MANQUANT] %s (%s)
" "$app" "$label"
            missing=1
        fi
    done
}

check_any() {
    label=$1
    shift
    found=0
    for app in "$@"; do
        if command -v "$app" >/dev/null 2>&1; then
            found=1
            break
        fi
    done
    if [ "$found" -eq 0 ]; then
        printf "[MANQUANT] %s
" "$label"
        missing=1
    fi
}

echo "===== ENVIRONNEMENTS ====="
check_any "Hyprland" Hyprland hyprland
check_any "Mango" mango mangowm
check ly ly
check hyprlock hyprlock

echo
echo "===== LOGICIELS PRINCIPAUX ====="
check général kitty fish waybar fuzzel dolphin swaybg

echo
echo "===== CAPTURES ET AUDIO ====="
check captures grim slurp satty pamixer playerctl pavucontrol flameshot
check audio pipewire wireplumber wpctl

echo
echo "===== APPLICATIONS ====="
check applications librewolf neovim fastfetch cava

echo
echo "===== OUTILS TECHNIQUES ====="
check outils git rg fd gcc make bc bash awk pkill file ldd

echo
echo "===== INTEGRATION WAYLAND ====="
check portail xdg-desktop-portal
check portail-hyprland xdg-desktop-portal-hyprland

echo
echo "===== POLICES ====="
if command -v fc-list >/dev/null 2>&1; then
    if ! fc-list : family | grep -qi "JetBrains"; then
        echo "[MANQUANT] Police JetBrains Mono Nerd Font"
        missing=1
    fi
else
    echo "[MANQUANT] fc-list (fontconfig)"
    missing=1
fi

echo
echo "===== THEMES ====="
if [ ! -d /usr/share/themes/Breeze-Dark ] && [ ! -d "$HOME/.local/share/themes/Breeze-Dark" ]; then
    echo "[MANQUANT] Thème GTK Breeze-Dark"
    missing=1
fi
if [ ! -d /usr/share/icons/Adwaita ] && [ ! -d "$HOME/.local/share/icons/Adwaita" ]; then
    echo "[MANQUANT] Icônes Adwaita"
    missing=1
fi

echo
echo "===== BIBLIOTHEQUES MANQUANTES ====="
if command -v ldd >/dev/null 2>&1; then
    for app in Hyprland hyprland mango mangowm waybar kitty dolphin grim satty; do
        bin=$(command -v "$app" 2>/dev/null) || continue
        if command -v file >/dev/null 2>&1 && file -Lb "$bin" 2>/dev/null | grep -q ELF; then
            libs=$(ldd "$bin" 2>/dev/null | grep "not found" || true)
            if [ -n "$libs" ]; then
                echo "[MANQUANT] Bibliothèques de $app :"
                printf "%s
" "$libs"
                missing=1
            fi
        fi
    done
fi

echo
if [ "$missing" -eq 0 ]; then
    echo "Aucune dépendance manquante détectée."
else
    echo "Vérification terminée : des dépendances sont manquantes."
fi
