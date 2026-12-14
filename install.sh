#!/usr/bin/env bash
set -e

cd "$(dirname "$0")"

ALL=0
APPLY=0

# y/n/a, a says yes to everything after
ask() {
    if [ "$ALL" = 1 ]; then
        return 0
    fi
    read -r -p "$1 [y/n/a] " answer
    case "$answer" in
        a|A) ALL=1; return 0 ;;
        y|Y) return 0 ;;
        *) return 1 ;;
    esac
}

# y/n only, ignores ALL
ask_bin() {
    read -r -p "$1 [y/n] " answer
    case "$answer" in
        y|Y) return 0 ;;
        *) return 1 ;;
    esac
}

echo "- THIS SCRIPT IS MADE FOR FEDORA, ON OTHER DISTROS THE STEPS THAT USE DNF ARE SKIPPED AND YOU NEED TO INSTALL THOSE PACKAGES YOURSELF"
echo "- YOU NEED TO INSTALL MANUALLY: PAID CURSOR PACK (OPTIONAL), CODIUM SETTINGS AND FONTS"
echo ""

read -r -p "Folder with the extracted Mitya-Lynette .ani files (leave empty to skip): " LYNETTE

if ask_bin "Also apply the theme after installing?"; then
    APPLY=1
fi

if ask "Install the KDE theme?"; then

    if ask "Install the color scheme?"; then
        mkdir -p ~/.local/share/color-schemes
        cp kde/colors/Mitya.colors ~/.local/share/color-schemes/
        if [ "$APPLY" = 1 ]; then
            plasma-apply-colorscheme Mitya
        fi
    fi

    if ask "Install the window decoration?"; then
        mkdir -p ~/.local/share/kwin/decorations
        rm -rf ~/.local/share/kwin/decorations/snowglobe5.mitya.decoration
        cp -r kde/decoration ~/.local/share/kwin/decorations/snowglobe5.mitya.decoration
        if [ "$APPLY" = 1 ]; then
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key library org.kde.kwin.aurorae
            kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key theme snowglobe5.mitya.decoration
            dbus-send --session --type=method_call --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure
        fi
    fi

    if ask "Install the icons?"; then
        if command -v dnf > /dev/null; then
            if ask "Install Papirus (needed for the icons that are not recolored, uses sudo dnf)?"; then
                sudo dnf install -y papirus-icon-theme || echo "Papirus install failed, install papirus-icon-theme manually"
            fi
        else
            echo "dnf not found, install papirus-icon-theme manually"
        fi
        mkdir -p ~/.local/share/icons
        rm -rf ~/.local/share/icons/Mitya-Icons
        cp -r kde/icons/Mitya-Icons ~/.local/share/icons/
        # otherwise plasma keeps showing the old icons
        rm -f ~/.cache/icon-cache.kcache
        if [ "$APPLY" = 1 ]; then
            if [ -x /usr/libexec/plasma-changeicons ]; then
                /usr/libexec/plasma-changeicons Mitya-Icons
            else
                kwriteconfig6 --file kdeglobals --group Icons --key Theme Mitya-Icons
            fi
        fi
    fi

    if ask "Install the cursors?"; then
        mkdir -p ~/.icons
        rm -rf ~/.icons/Mitya-Cursor
        cp -r kde/cursors/Mitya-Cursor ~/.icons/
        if [ -n "$LYNETTE" ]; then
            # don't stop the whole install if lynette fails
            bash kde/cursors/install-lynette.sh "$LYNETTE" || echo "Mitya-Lynette skipped"
        fi
        if [ "$APPLY" = 1 ]; then
            plasma-apply-cursortheme Mitya-Cursor
        fi
    fi

    if ask "Install the Konsole profile?"; then
        mkdir -p ~/.local/share/konsole
        cp kde/konsole/Mitya.profile kde/konsole/mitya_03.png ~/.local/share/konsole/
        # konsole wants an absolute path for the wallpaper
        sed "s|^Wallpaper=.*|Wallpaper=$HOME/.local/share/konsole/mitya_03.png|" kde/konsole/Mitya.colorscheme > ~/.local/share/konsole/Mitya.colorscheme
        if [ "$APPLY" = 1 ]; then
            kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Mitya.profile
        fi
    fi

    if ask "Install the animated wallpaper?"; then
        if command -v dnf > /dev/null; then
            if ask "Install cava and the websocket packages (uses sudo dnf)?"; then
                sudo dnf install -y cava python3-websockets qt6-qtwebsockets || echo "Install failed, install cava, python3-websockets and qt6-qtwebsockets manually"
            fi
            if ask "Install Plasma Audio Visualizer for its C++ plugin (adds its OBS repository, uses sudo dnf)?"; then
                # || true because it errors if the repo is already there
                sudo dnf config-manager addrepo --from-repofile="https://download.opensuse.org/repositories/home:luisbocanegra/Fedora_$(rpm -E %fedora)/home:luisbocanegra.repo" || true
                sudo dnf install -y plasma-audio-visualizer || echo "Plasma Audio Visualizer install failed, see https://github.com/luisbocanegra/plasma-audio-visualizer"
            fi
        else
            echo "dnf not found, install cava and the Python/Qt websocket packages manually"
            echo "For the C++ plugin (optional) see https://github.com/luisbocanegra/plasma-audio-visualizer"
        fi
        mkdir -p ~/.local/share/plasma/wallpapers
        rm -rf ~/.local/share/plasma/wallpapers/snowglobe5.mitya.wallpaper
        cp -r kde/wallpaper ~/.local/share/plasma/wallpapers/snowglobe5.mitya.wallpaper
        if [ "$APPLY" = 1 ]; then
            dbus-send --session --type=method_call --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
                string:'desktops().forEach(function (d) { d.wallpaperPlugin = "snowglobe5.mitya.wallpaper" })'
        fi
    fi

    if ask "Use the Mitya icon for the application launcher?"; then
        mkdir -p ~/.local/share/mitya
        cp kde/launcher.png ~/.local/share/mitya/launcher.png
        if [ "$APPLY" = 1 ]; then
            dbus-send --session --type=method_call --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript \
                string:"panels().forEach(function (p) { p.widgets('org.kde.plasma.kickoff').forEach(function (w) { w.currentConfigGroup = ['General']; w.writeConfig('icon', '$HOME/.local/share/mitya/launcher.png'); w.reloadConfig() }) })"
        fi
    fi

fi

# a was only for the kde part
ALL=0

if ask "Install the Spicetify theme?"; then
    if command -v spicetify > /dev/null; then
        THEMES="$(spicetify path userdata)/Themes"
        mkdir -p "$THEMES"
        rm -rf "$THEMES/Mitya"
        cp -r spicetify/Mitya "$THEMES/"
        if [ "$APPLY" = 1 ]; then
            spicetify config current_theme Mitya color_scheme Mitya overwrite_assets 1
            spicetify apply
        fi
    else
        echo "spicetify not found, skipped"
    fi
fi

if [ "$APPLY" = 1 ]; then
    systemctl --user restart plasma-plasmashell || true
fi
echo "Done"