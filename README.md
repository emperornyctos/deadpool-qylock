# deadpool sddm theme (｡•̀ᴗ-)✧

a clean and sharp sddm theme for qt6 inspired by qylock.

<img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/58eda00b-23bf-4a3d-9427-964789ad311a" />

## features (ﾉ◕ヮ◕)ﾉ*:･ﾟ✧

- live wallpaper support (mp4 / webm) with fallback image
- gif logo support
- red falling petals
- glass card with 0px corners
- tinos nerd font
- simple and clean layout

## requirements (・ω・)b

**debian / ubuntu**
```bash
sudo apt install sddm qml6-module-qtmultimedia qml6-module-qtquick-effects qml6-module-qtquick-controls
```

**arch**
```bash
sudo pacman -S sddm qt6-multimedia qt6-multimedia-ffmpeg qt6-declarative qt6-svg
```

**fedora**
```bash
sudo dnf install sddm qt6-qtmultimedia qt6-qtdeclarative qt6-qtsvg
```

you also need `tinos nerd font` installed on your system.

## install (•̀ᴗ•́)و

1. copy the theme folder to sddm themes:
```bash
sudo cp -r deadpool-qylock /usr/share/sddm/themes/
```

2. put your video and gif inside `assets/`:
- `assets/deadpool_live.mp4`
- `assets/logo.gif`
- `assets/fallback.jpg` (optional)

3. enable the theme in `/etc/sddm.conf.d/theme.conf`:
```ini
[Theme]
Current=deadpool-qylock
```

## preview before reboot (｡･ω･｡)

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/deadpool-qylock
```

## customize (つ✧ω✧)つ

edit `theme.conf` to change colors, blur, font, petals, or media paths.
