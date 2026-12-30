# kde6-w10

[Türkçe](README.md)

A Windows 10 look for KDE Plasma 6. Tested on Fedora 45 with Plasma 6.8.

![W10 Dark theme](screenshots/dark.png)

## Installation

```bash
./setup.sh
```

The script first backs up the settings it changes to `~/.local/share/kde6-w10-yedek/`. It is safe to run again, and running it again is also how you update.

| Option | Effect |
|---|---|
| `-y` | Do not ask questions |
| `--dark` / `--light` | Apply the dark or light theme. Without it, the script asks |
| `--accent "#00d3b8"` | Use this color instead of Windows blue. Later runs remember it, `--accent blue` goes back |
| `--no-klassy` | Do not install Klassy or touch its settings |
| `--no-panel` | Do not change the panel layout |

Restart the panel when it finishes:

```bash
systemctl --user restart plasma-plasmashell.service
```

Both themes are installed, only the one you choose is applied. To switch to light later:

```bash
plasma-apply-colorscheme W10Light
plasma-apply-desktoptheme w10-light
```

Use `W10Dark` and `w10-dark` to go back. For light windows with a dark taskbar, combine `W10Light` with `w10-dark`.

## What's inside

| Path | What it does |
|---|---|
| `renk-semasi/` | W10 Dark and W10 Light color schemes |
| `plasma-stili/` | W10 Dark and W10 Light Plasma styles: panel, task buttons and square popups |
| `plasmoid/…baslat10` | Tiled start menu. Live tiles: calendar, media, weather, CPU, GPU, RAM |
| `plasmoid/…peek10` | Thin "show desktop" button that peeks at the desktop when you hover over it. Also brings taskbar icons closer to their Windows 10 size |
| `plasmoid/…tepsi10` | Compact popup for hidden tray icons |

## Klassy

Window decorations and the application style come from [Klassy](https://github.com/paulmcauley/klassy), which is not included in this repository. If it is missing, the script downloads and builds it from the official repository on Fedora (needs `sudo`). On other distributions, install Klassy yourself first, then run the script.

The preset used is **Defenestrated 10**. To pick it by hand: Klassy settings → Presets… → Defenestrated 10 → Load. The script also removes the outline that the preset draws around windows, leaving only the shadow. To get it back, change Window Outline Style in the Klassy settings.

The script builds Klassy's `plasma6.6` branch. For another branch: `KLASSY_DAL=master ./setup.sh`

## Known issues

- `tepsi10` relies on internals of the KDE system tray, so a major Plasma update may break it. If it cannot find the tray, KDE's own arrow stays visible.
- A custom accent color in System Settings overrides the selection colors of the scheme. Keep the accent color set to "From current color scheme" and run the script with `--accent` if you want another color. Very bright colors are darkened a little so that white text stays readable.

## Credits and license

This project is licensed under [GPL-3.0-or-later](LICENSE). Parts derived from other projects keep their own licenses:

- `baslat10`: a fork of [Zren/plasma-applet-tiledmenu](https://github.com/Zren/plasma-applet-tiledmenu), GPL-2.0+. Taken from the `huso` branch (`e27fbc3`) of [huseyincangunduz/plasma-applet-tiledmenu](https://github.com/huseyincangunduz/plasma-applet-tiledmenu) and now developed here.
- `plasma-stili/`: derived from Klassy Dark and Klassy Light (Paul A McAuley) and KDE's default Plasma style, [LGPL](LICENSES/LGPL-2.1.txt).
- The color schemes are based on KDE's Breeze template, LGPL-2.0-or-later.

Windows is a trademark of Microsoft. This project is not affiliated with Microsoft and contains no Microsoft logos, icons or fonts.
