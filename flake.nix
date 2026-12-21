{
  description = "Custom KDE Plasma pager widget";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;

      mkPager = pkgs:
        pkgs.stdenvNoCC.mkDerivation {
          pname = "plasma-applet-pager";
          version = "1.0.0";
          src = nixpkgs.lib.cleanSource ./.;
          dontBuild = true;
          installPhase = ''
            runHook preInstall
            install -d "$out/share/plasma/plasmoids/org.custom.pager"
            cp -r metadata.json contents "$out/share/plasma/plasmoids/org.custom.pager/"
            runHook postInstall
          '';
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

      nixosModules.default = { pkgs, ... }: {
        environment.systemPackages = [
          self.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };

      homeManagerModules.default = { pkgs, ... }: {
        home.packages = [
          self.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
      };
    };
}
