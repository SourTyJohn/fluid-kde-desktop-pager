{
  description = "Custom KDE Plasma pager widget";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = lib.genAttrs systems;

      mkPager = pkgs:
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
            runHook postInstall
          '';
        };

      # Builds a module for NixOS or Home Manager that installs the widget.
      mkModule = installPackage:
        { config, lib, pkgs, ... }:
        {
          options.programs.plasmaPager.enable =
            lib.mkEnableOption "the custom Plasma pager widget";

          config = lib.mkIf config.programs.plasmaPager.enable (installPackage (mkPager pkgs));
        };
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          pager = mkPager pkgs;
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
