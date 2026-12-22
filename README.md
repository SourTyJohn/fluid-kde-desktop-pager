# Pager

Minimal KDE Plasma 6 pager widget: one cell per virtual desktop, the current desktop is highlighted and clicking a cell switches to it.

## Features

- Grid layout matching the KDE virtual desktop layout
- Window outlines with active/inactive state, attention highlighting and icons
- Drag window previews between desktops, or hover an external drag over a desktop for one second to switch
- Add, remove or configure virtual desktops from the context menu
- Per-cell content: window outlines/icons, desktop number, desktop name, or no text
- Mouse-wheel desktop switching with optional wrap-around
- Tooltip listing windows on each desktop
- Separate desktop and window corner radii, borders, spacing, font size and icon size
- Independent background opacity for current and inactive desktops
- Optional custom color palette instead of Plasma theme colors
- Optional limiting of windows to the current screen

## Requirements

- KDE Plasma 6 (widget API 6.0 or newer)
- NixOS or Home Manager for the declarative installation (x86_64-linux, aarch64-linux)
- KWin (the default Plasma compositor) for switching desktops

## Installation

### NixOS

Add the project as a flake input and import `nixosModules.default`:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    pager = {
      url = "path:/path/to/pager"; # or git+file:///path/to/pager
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, pager, ... }: {
    nixosConfigurations.myhost = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        pager.nixosModules.default
        ({ ... }: {
          programs.plasmaPager.enable = true;
        })
        ./configuration.nix
      ];
    };
  };
}
```

`nixos-rebuild switch` and re-login, then add the **Pager** widget from Plasma's *Add Widgets* dialog.

### Home Manager

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    pager = {
      url = "path:/path/to/pager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, pager, ... }: {
    homeConfigurations."user@host" = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      modules = [
        pager.homeManagerModules.default
        ({ ... }: {
          programs.plasmaPager.enable = true;
        })
        ./home.nix
      ];
    };
  };
}
```

Run `home-manager switch` and re-login (or restart `plasmashell`), then add the **Pager** widget from Plasma's *Add Widgets* dialog.

### Options

| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `programs.plasmaPager.enable` | bool | `false` | Install the widget |

### Manual installation (outside Nix)

```sh
kpackagetool6 --type Plasma/Applet --install .
# after changes:
kpackagetool6 --type Plasma/Applet --upgrade .
```

## Customizing visuals

Visuals and behavior are set in Plasma's applet configuration, for example with plasma-manager:

```nix
programs.plasma.panels = [
  {
    widgets = [
      {
        name = "org.custom.pager";
        config.Appearance = {
          cornerRadius = 6;
          borderWidth = 1;
          spacing = 2;
          display = "icons"; # "none", "number", "text", or "icons"
          showWindowOutlines = false;
          showWindowIcons = true;
          useThemeColors = false;
          currentColor = "#3daee9";
          backgroundColor = "#1b1e20";
        };
        config.Behavior = {
          wheelNavigation = true;
          wrapPage = true;
          showOnlyCurrentScreen = false;
          currentDesktopSelected = "showDesktop"; # "doNothing" or "showDesktop"
        };
      }
    ];
  }
];
```

They can also be changed at runtime: right-click the widget in a panel or desktop and open **Configure Pager…**.
