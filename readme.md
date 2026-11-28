## Vérification des dépendances

Avant d'utiliser le Rice, il est possible de vérifier les logiciels, les dépendances, les polices et les ressources nécessaires.

Ces vérifications sont compatibles avec **Bash et Fish**, sur les distributions Linux.

### 1. Vérifier les logiciels et outils

```sh
sh -c '
check() {
    label="$1"
    shift
    echo
    echo "===== $label ====="
    for app in "$@"; do
        if command -v "$app" >/dev/null 2>&1; then
            printf "[OK]      %s\n" "$app"
        else
            printf "[ABSENT]  %s\n" "$app"
        fi
    done
}

check "ENVIRONNEMENTS ET SESSION" \
    hyprland mango ly hyprlock

check "LOGICIELS PRINCIPAUX" \
    kitty fish waybar fuzzel dolphin swaybg

check "CAPTURES ET AUDIO" \
    grim slurp satty pamixer playerctl pavucontrol flameshot

check "APPLICATIONS ET PERSONNALISATION" \
    librewolf neovim fastfetch cava rofi

check "DEPENDANCES TECHNIQUES" \
    git rg fd gcc make bc bash awk pkill

check "OUTILS DE POLICES" \
    fc-list fc-match fc-cache

check "SERVICES ET INTEGRATION WAYLAND" \
    pipewire wireplumber wpctl xdg-desktop-portal \
    xdg-desktop-portal-hyprland xdg-desktop-portal-wlr
'
```

### 2. Vérifier les bibliothèques, polices et thèmes

À exécuter depuis la racine du dépôt :

```sh
sh -c '
echo "===== BIBLIOTHEQUES MANQUANTES ====="
if ! command -v ldd >/dev/null 2>&1; then
    echo "[ABSENT] ldd : vérification impossible"
else
    found=0
    for app in hyprland mango waybar kitty dolphin grim satty; do
        bin=$(command -v "$app" 2>/dev/null) || continue
        if file -Lb "$bin" 2>/dev/null | grep -q ELF; then
            missing=$(ldd "$bin" 2>/dev/null | grep "not found")
            if [ -n "$missing" ]; then
                echo "[MANQUANT] $app"
                printf "%s\n" "$missing"
                found=1
            fi
        fi
    done
    [ "$found" -eq 0 ] && echo "[OK] Aucune bibliothèque manquante détectée"
fi

echo
echo "===== POLICES ====="
for font in "JetBrainsMono Nerd Font" "Waycat" "Skulltype"; do
    if fc-list : family 2>/dev/null | grep -qi "$font"; then
        echo "[OK] $font"
    else
        echo "[ABSENT] $font"
    fi
done

echo
echo "===== THEMES GTK ====="
for path in /usr/share/themes/Breeze-Dark /usr/share/icons/Adwaita; do
    if [ -d "$path" ]; then
        echo "[OK] $path"
    else
        echo "[ABSENT] $path"
    fi
done

echo
echo "===== FONDS DECRAN DU DEPOT ====="
for file in wallpaper/aes.jpg wallpaper/starwars.png; do
    if [ -f "$file" ]; then
        echo "[OK] $file"
    else
        echo "[ABSENT] $file"
    fi
done
'
```

**Remarque :** ces commandes vérifient les exécutables, certaines bibliothèques dynamiques et les ressources du Rice. Elles ne remplacent pas une vérification exhaustive des dépendances propres à chaque distribution.

Elles n'installent et ne modifient rien.
