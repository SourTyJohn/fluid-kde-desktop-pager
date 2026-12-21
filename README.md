# Pager

Minimal KDE Plasma 6 pager widget: shows one cell per virtual desktop, highlights the current one and switches desktops on click.

## Files

- `metadata.json` – Plasma applet package metadata
- `contents/ui/main.qml` – widget implementation
- `flake.nix` – Nix package, NixOS module and Home Manager module

## Install

Local development (copies the package to `~/.local/share/plasma/plasmoids`):

```sh
kpackagetool6 --type Plasma/Applet --install .
# re-run with --upgrade after changes
kpackagetool6 --type Plasma/Applet --upgrade .
```

Then add the "Pager" widget to a panel or desktop.

With NixOS (`configuration.nix`):

```nix
{
  inputs.pager.url = "path:/path/to/pager";

  outputs = { nixpkgs, pager, ... }: {
    nixosConfigurations.host = nixpkgs.lib.nixosSystem {
      modules = [
        pager.nixosModules.default
        ./configuration.nix
      ];
    };
  };
}
```

With Home Manager:

```nix
{
  imports = [ pager.homeManagerModules.default ];
}
```

Or directly from the flake:

```sh
nix profile install .#plasma-applet-pager
```
