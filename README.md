# Pager

A hightly customizable virtual desktop switcher for KDE Plasma 6 and KWin. Click a desktop or scroll over the pager to switch.

Tested on NixOS with flake configuration: https://github.com/SourTyJohn/nixos-config

![KDE Plasma pager with desktop previews widened to fit application icons](screenshots/pager_icons_widen.png)

## Features

- Grid layout matching the KDE virtual desktop layout
- Optionally dim empty desktops, except the current one. Minimized windows count as open.
- Drag positioned window icons between desktops, or hover an external drag over a desktop for one second to switch
- Add, remove or configure virtual desktops from the context menu
- Per-cell content: application icons, desktop number, desktop name, or no text
- Mouse-wheel desktop switching with optional wrap-around
- Tooltip listing windows on each desktop
- Desktop corner radius, borders, spacing, font size and icon size
- Independent background opacity for current and inactive desktops
- Optional custom color palette instead of Plasma theme colors
- Optional limiting of windows to the current screen

## Installation

### Kubuntu, Debian, Fedora KDE, Arch Linux, Manjaro, and openSUSE

These distributions use the same installation steps when running **KDE Plasma 6**. No compilation or `sudo` is needed.

1. Download `fluid-kde-desktop-pager.plasmoid` from the [latest release](https://github.com/SourTyJohn/kde-pager/releases/latest) under **Assets**. Leave it packaged.
2. Right-click the desktop and choose **Add Widgets…**.
3. Open **Get New Widgets… → Install Widget From Local File…** and select the downloaded `.plasmoid` file.

**Terminal alternative:** Open a terminal in the folder containing the download and run:

```sh
kpackagetool6 --type Plasma/Applet --install ./fluid-kde-desktop-pager.plasmoid
```

To update an existing installation, download the new release and replace `--install` with `--upgrade`.

### NixOS or Home Manager

Add the pager to your flake inputs:

```nix
inputs.pager.url = "github:SourTyJohn/fluid-kde-desktop-pager";
```

Add `inputs.pager.nixosModules.default` (NixOS) or `inputs.pager.homeManagerModules.default` (Home Manager) to your `modules` list. Set `programs.plasmaPager.enable = true;` in the corresponding configuration and apply it.

### Install from source

From the repository root:

```sh
kpackagetool6 --type Plasma/Applet --install .
# after changes:
kpackagetool6 --type Plasma/Applet --upgrade .
```

### Add the pager to your panel

Open **Add Widgets…**, search for **Pager**, and drag it onto your panel. If it isn't listed, log out and back in. The pager appears when you have at least two virtual desktops. You can add desktops in **System Settings → Window Management → Virtual Desktops**.

## Customization

Right-click the widget and select **Configure Pager…** to adjust colors, spacing, corner radius, icons, and scroll behavior.

- **Dynamic width** lets desktop previews grow on horizontal panels to fit labels or a single row of full-size icons.
- **Dim empty desktops** fades unoccupied desktops without dimming the current one.

With [plasma-manager](https://github.com/nix-community/plasma-manager), add this entry to your panel's `widgets` list:

```nix
{
  name = "sourtyjohn.pager";
  config.Appearance = {
    display = "icons"; # "icons", "number", "text", or "none"
    cornerRadius = 6;
    spacing = 3;
    dimEmptyDesktops = true;
    dynamicWidth = true;
  };
  config.Behavior.wrapPage = true;
}
```

See [all settings and defaults](contents/config/main.xml).

## Based on KDE Plasma's Pager

This widget is based on [KDE Plasma's default Pager](https://invent.kde.org/plasma/plasma-desktop/-/tree/master/applets/pager). Its [QML implementation](https://invent.kde.org/plasma/plasma-desktop/-/blob/master/applets/pager/qml/main.qml) provided the basis for the desktop grid, scrolling, and drag behavior.
