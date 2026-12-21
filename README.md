# Pager

Minimal KDE Plasma 6 pager widget: one cell per virtual desktop, the current desktop is highlighted and clicking a cell switches to it.

## Features

- Grid layout matching the KDE virtual desktop layout
- Content per cell is configurable: window icons, desktop number, or desktop name
- Configurable corner radius and border width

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

Visuals are set in Plasma's applet configuration, for example with plasma-manager:

```nix
programs.plasma.panels = [
  {
    widgets = [
      {
        name = "org.custom.pager";
        config.Appearance = {
          cornerRadius = 6;
          borderWidth = 1;
          display = "icons"; # "icons", "number", or "text"
        };
      }
    ];
  }
];
```

They can also be changed at runtime: right-click the widget in a panel or desktop and open **Configure Pager… → Appearance**.
