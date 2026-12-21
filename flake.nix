{
  description = "Custom KDE Plasma pager widget";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = lib.genAttrs systems;

      mkPager = pkgs:
        { cornerRadius ? 3
        , borderWidth ? 1
        , display ? "text"
        }:
        let
          mainXml = pkgs.writeText "main.xml" (
            lib.replaceStrings
              [
                ''<entry name="cornerRadius" type="Int"><default>3</default></entry>''
                ''<entry name="borderWidth" type="Int"><default>1</default></entry>''
                ''<entry name="display" type="String"><default>text</default></entry>''
              ]
              [
                ''<entry name="cornerRadius" type="Int"><default>${toString cornerRadius}</default></entry>''
                ''<entry name="borderWidth" type="Int"><default>${toString borderWidth}</default></entry>''
                ''<entry name="display" type="String"><default>${display}</default></entry>''
              ]
              (builtins.readFile ./contents/config/main.xml)
          );
        in
        pkgs.stdenvNoCC.mkDerivation {
          pname = "plasma-applet-pager";
          version = "1.0.0";
          src = lib.cleanSource ./.;
          dontBuild = true;

          installPhase = ''
            runHook preInstall
            appletDir="$out/share/plasma/plasmoids/org.custom.pager"
            install -d "$appletDir"
            cp -r metadata.json contents "$appletDir/"
            chmod -R u+w "$appletDir"
            install -Dm644 ${mainXml} "$appletDir/contents/config/main.xml"
            runHook postInstall
          '';
        };

      # Builds a module for NixOS or Home Manager that installs the widget
      # configured with the given defaults.
      mkModule = installPackage:
        { config, lib, pkgs, ... }:
        let
          cfg = config.programs.plasmaPager;
        in
        {
          options.programs.plasmaPager = {
            enable = lib.mkEnableOption "the custom Plasma pager widget";
            cornerRadius = lib.mkOption {
              type = lib.types.ints.unsigned;
              default = 3;
              description = "Corner radius of desktop cells in pixels (0 for square corners).";
            };
            borderWidth = lib.mkOption {
              type = lib.types.ints.unsigned;
              default = 1;
              description = "Border width of desktop cells in pixels (0 to disable borders).";
            };
            display = lib.mkOption {
              type = lib.types.enum [ "icons" "number" "text" ];
              default = "text";
              description = "What to show in each desktop cell: minimized window icons, the desktop number, or the desktop name.";
            };
          };

          config = lib.mkIf cfg.enable (installPackage (mkPager pkgs {
            inherit (cfg) cornerRadius borderWidth display;
          }));
        };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pager = mkPager pkgs { };
        in
        {
          default = pager;
          plasma-applet-pager = pager;
        });

      nixosModules.default = mkModule (pkg: {
        environment.systemPackages = [ pkg ];
      });

      homeManagerModules.default = mkModule (pkg: {
        home.packages = [ pkg ];
      });
    };
}
