# Mitya KDE Theme

MITYA (GENSHIN) KDE THEME (+ SPICETIFY & CODIUM) :3

<p align="center"><img src="./screenshots/mitya.jpg" alt="mitya" width="50%"></p>

## Prerequisites

KDE Plasma 6 (tested on Fedora 45 with Plasma 6.8, Wayland) and [Spicetify](https://spicetify.app) for the Spotify theme.

## Install
Run `bash install.sh` from the repo folder. It works fully on Fedora only, on other distros the dnf steps are skipped and you need to install those packages yourself. NOT AUTOMATED: CODIUM SETTINGS, PAID CURSOR PACK (conversion automated, not buying :3), FONTS.

## Fonts

The fonts used in the theme are: [Maple Mono](https://github.com/subframe7536/maple-font) and [IBM Plex Sans](https://fonts.google.com/specimen/IBM+Plex+Sans)

## Spicetify
> This is an UNSTABLE CSS edit based on what I see in my Spotify client. Any Spotify update can break it, and since I don't use all of Spotify's features, a lot of stuff is probably broken.

To install it copy the `Mitya` folder from `spicetify/` into the `Themes` folder inside the path printed by `spicetify path userdata`. Then select the theme and apply it:

```bash
spicetify config current_theme Mitya color_scheme Mitya overwrite_assets 1
spicetify apply
```

The theme assumes you have installed the Maple Mono font. If not, it will fall back to another font. Credits for this theme are below.

![spicetify screenshot](./screenshots/spicetify.png)

## Codium/VSCode
Install [Catppuccin Theme](https://open-vsx.org/vscode/item?itemName=Catppuccin.catppuccin-vsc) and [background extension](https://open-vsx.org/vscode/item?itemName=shalldie.background). Download the image from `codium/` and save it somewhere on your machine then add this to `settings.json` for the theme colors:

```json
"workbench.colorTheme": "Catppuccin Mocha",
"catppuccin.accentColor": "lavender",
"terminal.integrated.minimumContrastRatio": 1,
"catppuccin.colorOverrides": {
    "mocha": {
        "rosewater": "#E4E0F8", "flamingo": "#D0D1F7", "pink": "#D98BC4", "mauve": "#BABBF3",
        "red": "#D98BC4", "maroon": "#E3A8D3", "peach": "#C9BAA4", "yellow": "#DACDB9",
        "green": "#8FD9C8", "teal": "#8FD9C8", "sky": "#A6E3E2", "sapphire": "#9CD6D5",
        "blue": "#9A8DE6", "lavender": "#9A8DE6",
        "text": "#CBC5E6", "subtext1": "#B9B3DA", "subtext0": "#A69FC9",
        "overlay2": "#948DB8", "overlay1": "#7C75A0", "overlay0": "#635C88",
        "surface2": "#463F6C", "surface1": "#3D3760", "surface0": "#332E4E",
        "base": "#2A2640", "mantle": "#26223A", "crust": "#221E34"
    }
},
```

and this for the background (the hover effect is a bit of a css injection so it could break at any time):


```json
"background.sidebar": {
    "images": ["file:///absolute/path/to/image.png"],
    "size": "auto 180px",
    "position": "100% 100%",
    "styles": [
        {
            "opacity": "1",
            "mix-blend-mode": "normal",
            "transition": "opacity 0.2s ease",
            "--mitya-hover": "0; } .split-view-view > .part.sidebar:hover > .content::after { opacity: 0 !important; } .split-view-view > .part.sidebar > .content::after { --mitya-hover: 0"
        }
    ]
},
```
I also changed the editor font to Maple Mono.

![codium screenshot](./screenshots/codium.png)

## KDE

### Window decoration
The window's inner and outer borders are based on his tap skill object. There are randomly generated patterns on the windows, which come from his scarf and the same skill object. You can customize the size and shimmer opacity with sliders.

To install run this from the repo folder, then select the theme in System Settings > Colors & Themes > Window Decorations:

```bash
mkdir -p ~/.local/share/kwin/decorations
cp -r kde/decoration ~/.local/share/kwin/decorations/snowglobe5.mitya.decoration
```

>IF YOU CHANGE SETTINGS (SCALING AND SHIMMER) FROM THE KDE SETTINGS GUI, THERE IS A BUG WHERE THE SETTINGS DIALOG SENDS RELOADCONFIG TO KWIN ONLY ON THE FIRST APPLY EACH TIME YOU OPEN IT, SO KWIN DOESN'T UPDATE THE DECORATIONS OF ALREADY OPEN WINDOWS. THE VALUE IS STILL SAVED TO `~/.config/auroraerc`. TO APPLY THE CHANGE TO OPEN WINDOWS, CONFIRM WITH OK AND REOPEN THE DIALOG FOR THE NEXT CHANGE, OR TRIGGER THE SIGNAL IN ANOTHER WAY, E.G., `dbus-send --session --type=signal /KWin org.kde.KWin.reloadConfig`, OR SWITCH TO ANOTHER THEME AND COME BACK TO MITYA.

![win deco screenshot](./screenshots/deco_1.png)
![win deco screenshot](./screenshots/deco_2.png)

### Colors

```bash
mkdir -p ~/.local/share/color-schemes
cp kde/colors/Mitya.colors ~/.local/share/color-schemes/
plasma-apply-colorscheme Mitya
```
System Settings > Colors & Themes > Colors

![colors screenshot](./screenshots/colors.png)

### Konsole

```bash
mkdir -p ~/.local/share/konsole
cp kde/konsole/Mitya.profile kde/konsole/mitya_03.png ~/.local/share/konsole/
sed "s|^Wallpaper=.*|Wallpaper=$HOME/.local/share/konsole/mitya_03.png|" kde/konsole/Mitya.colorscheme > ~/.local/share/konsole/Mitya.colorscheme
```

Then set Mitya as the default profile in Konsole > Settings > Manage Profiles.

![konsole screenshot](./screenshots/konsole.png)


### Icons

Icons were created by changing the background colors of [DarK-icons](https://gitlab.com/sixsixfive/DarK-icons) to a gradient from purple to teal. Since having all the icons with this gradient would be a bit unpleasant to see, I only applied it to the application icons. The others depend on other packages (Papirus Dark and Breeze Dark), if you're missing them install them from the KDE Store (or sudo dnf install papirus-icon-theme).

```bash
mkdir -p ~/.local/share/icons
cp -r kde/icons/Mitya-Icons ~/.local/share/icons/
```
Settings > Colors & Themes > Icons

If you want to add a custom icon, you can edit the SVG to have this background:
```svg
<defs>
  <linearGradient id="mitya-bg" x1="0" y1="0" x2="0" y2="1">
    <stop offset="0" stop-color="#7C6CD7"/>
    <stop offset="1" stop-color="#B8F9F8"/>
  </linearGradient>
</defs>
```
Then use `fill="url(#mitya-bg)"` for the background shape.

![icons screenshot](./screenshots/icons.png)

### Wallpaper
Animated Mitya wallpaper. The image used is an official HoYoverse wallpaper. The little planets and the line from the image were redrawn as vector shapes. The planets get bigger and their white border is deformed, while the line bends more where it is farther from its center, making it taller or shorter. You can customize the effects, the max FPS and when to pause in the settings.

The animation pauses when there is no music or when windows cover the upper 2/3 of the wallpaper (the visible threshold is in the settings), and it starts again when you peek at the desktop. With adaptive FPS on, the frame rate drops with calm music (about 70% less CPU in my tests) and stays at the max with busy music.


It needs cava and, for the best performance, [Plasma Audio Visualizer](https://github.com/luisbocanegra/plasma-audio-visualizer/tree/main) installed with its C++ plugin (see its install instructions). Without this it falls back to a Python websocket.
```bash
sudo dnf install cava python3-websockets qt6-qtwebsockets
```

```bash
mkdir -p ~/.local/share/plasma/wallpapers
cp -r kde/wallpaper ~/.local/share/plasma/wallpapers/snowglobe5.mitya.wallpaper
```
Then go to Settings > Wallpaper and select Mitya as wallpaper type

![wallpaper gif](./screenshots/wallpaper.gif)


### Cursors

The base cursors are the Genshin Impact Mitya Cursor Pack by [qwuotie](https://vgen.co/qwuotie). It's a paid pack so it's not included here, you can get it [here](https://vgen.co/qwuotie/product/-p2u-genshin-impact-mitya-cursor-pack/f2a61b75-d365-4d1c-9052-f6d991ab0977). After extracting it run this from the repo folder (it needs win2xcur, `pip install --user win2xcur`):
```bash
bash kde/cursors/install-lynette.sh /path/to/extracted/folder
```
It also works on its own, just select Mitya-Lynette from System Settings > Colors & Themes > Cursors.

I added some extra cursors: Scarf for links and grab, electric stuff inspired by his NA for the arrows, and his hold E obj for selection. To install them run this from the repo folder, then select Mitya-Cursor from System Settings > Colors & Themes > Cursors:
```bash
mkdir -p ~/.icons
cp -r kde/cursors/Mitya-Cursor ~/.icons/
```

![cursors gif](./screenshots/cursors.gif)

If you don't want to buy the pack, Mitya-Cursor works anyway and uses Breeze for the missing cursors. There are also a lot of customizable cursors on the KDE Store, you can use one of them instead of Mitya-Lynette by changing the dependencies in `~/.icons/Mitya-Cursor/index.theme`:
```ini
Inherits=Your-Cursor-Theme,breeze_cursors
```

## Credits

### Spicetify

The Spotify theme is an edit of [text](https://github.com/spicetify/spicetify-themes/tree/master/text) by [darkthemer](https://github.com/darkthemer), part of [spicetify-themes](https://github.com/spicetify/spicetify-themes) and released under the MIT License (Copyright (c) 2019 morpheusthewhite, see `spicetify/Mitya/LICENSE-text`). The original theme is inspired by [spotify-tui](https://github.com/Rigellute/spotify-tui).

### Icons

Mitya-Icons is a recolor of [DarK-icons](https://gitlab.com/sixsixfive/DarK-icons) by Sixsixfive, licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The icons were recolored with the Mitya palette and some app icons were renamed or aliased. As required by the original license, Mitya-Icons is released under CC BY-SA 4.0 as well. Missing icons fall back to Papirus-Dark, Breeze Dark and hicolor, which are not included.

### Wallpaper

The cava process handling (`CavaPrimary.qml`, `CavaFallback.qml`, `tools/commandMonitor`) is adapted from [Plasma Audio Visualizer](https://github.com/luisbocanegra/plasma-audio-visualizer/tree/main) by Luis Bocanegra, released under GPL-3.0. The window coverage check (`WindowWatcher.qml`) is adapted from [Smart Video Wallpaper Reborn](https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn) by Luis Bocanegra, released under GPL-2.0-or-later, and modified to compute the covered area and to handle peeking at the desktop. For this reason the whole wallpaper package (`kde/wallpaper/`) is released under GPL-3.0 (see `kde/wallpaper/LICENSE`).


## Disclaimer

This is a non-commercial fan project. It is not affiliated with, endorsed by, or sponsored by HoYoverse.

The character images in this repository are edits of official artwork. Characters and artwork © HoYoverse, all rights reserved by the original right holders. They are not covered by this repository's license and are included for personal, non-commercial use only.

## Takedown requests

If you are a right holder and want any content removed, please open an issue on this repository: it will be taken down promptly.

## License

MIT, except the wallpaper (GPL-3.0) and the icons (CC BY-SA 4.0), see Credits.