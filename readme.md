## Vérification des dépendances

# Most Racist Rice V2

A dual desktop rice for **Hyprland** and **MangoWC**, designed to be portable across Linux distributions.

The project provides a coordinated desktop configuration, applications, scripts, fonts and wallpapers. Choose the environment you want and let the installer copy the corresponding configuration files.

## Features

- **Two desktop environments:** Hyprland and MangoWC.
- **Environment selection:** install Hyprland, MangoWC or both.
- **Non-destructive installation:** existing configuration files are preserved.
- **Automatic wallpaper setup:** wallpapers are copied to `~/.config/wallpaper/`.
- **Bundled fonts:** project fonts are copied into your local fonts directory.
- **French AZERTY keyboard layout.**
- **Fuzzel** application launcher.
- **Kitty** terminal.
- **Waybar** status bar.
- **Dolphin** file manager.
- **Ly** display manager (login manager).
- **Hyprlock** screen locker for Hyprland.

## Requirements

- A Linux distribution with a working graphical session.
- Bash.
- Git (to clone the repository).
- The software dependencies required by the selected desktop environment.

The project does not automatically install system packages. This avoids making assumptions about package managers and package names across Linux distributions.

## Installation

### 1. Clone the repository

```bash
git clone https://github.com/OxaC2000/most-racist-rice-V2
cd most-racist-rice-V2
```

### 2. Check dependencies

Run the dependency checker:

```bash
bash check-dependencies.sh
```

It checks for missing applications, tools, fonts, themes and some missing shared libraries.

Only missing items are displayed. The script does not install anything.

### 3. Install the rice

Run:

```bash
bash installation.sh
```

The installer lets you choose:

- **Hyprland**
- **MangoWC**
- **Both**

Follow the instructions displayed in the terminal.

### 4. Log in

If Ly is installed and configured as your display manager, select the appropriate desktop session from the login screen.

## Installation behaviour

The installer is designed to avoid overwriting existing personal configurations.

- Existing configuration files are preserved.
- Project configuration files are copied into their corresponding directories under `~/.config/`.
- Wallpapers are copied into `~/.config/wallpaper/`.
- Project fonts are copied into `~/.local/share/fonts/Most-Racist-Rice/`.
- The font cache is refreshed when `fc-cache` is available.

**Important:** The installer copies configuration files and resources. It does not install missing applications, drivers, desktop environments or system services.

## Dependency checker

The `check-dependencies.sh` script checks the software and resources expected by the project.

Run it whenever you want:

```bash
bash check-dependencies.sh
```

The output identifies missing dependencies so you can install them using your distribution's package manager.

Some applications are optional and may only be needed for particular features or personal workflows.

## Main applications

| Component | Application |
|---|---|
| Terminal | Kitty |
| Launcher | Fuzzel |
| File manager | Dolphin |
| Status bar | Waybar |
| Wallpaper utility | swaybg |
| Screen locker (Hyprland) | Hyprlock |
| Login manager | Ly |
| Browser | LibreWolf |
| Audio control | PipeWire / WirePlumber |
| Screenshots | grim, slurp, satty |

## Project structure

```text
most-racist-rice-V2/
├── hypr/                  # Hyprland configuration
├── mango/                 # MangoWC configuration
├── waybar/                # Waybar configuration and scripts
├── kitty/                 # Kitty configuration
├── fuzzel/                # Fuzzel configuration
├── fastfetch/             # Fastfetch configuration
├── cava/                  # Cava configuration
├── gtk-3.0/               # GTK 3 theme settings
├── gtk-4.0/               # GTK 4 theme settings
├── wallpaper/             # Wallpapers
├── nvim/                  # Neovim configuration
├── installation.sh        # Rice installer
├── check-dependencies.sh  # Dependency checker
└── readme.md              # Documentation
```

## Important notes

- Hyprland and MangoWC are separate desktop environments. Install the dependencies required by the environment you choose.
- Ly is the login manager; Hyprlock is the screen locker used by the Hyprland configuration. They have different purposes.
- Wallpapers are referenced from `~/.config/wallpaper/`.
- The project does not include Spotify or OpenRGB as required components.
- The configuration is intended to be adaptable to different Linux distributions and hardware.

## Disclaimer

This project is provided as a personal desktop configuration. Hardware, display servers, package availability and Linux distribution differences may require additional adjustments.

Always review the configuration and installation scripts before running them.