{
  description = "Focus, cycle or launch application windows by shortcut";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
    in
    {
      packages = forAllSystems (system: {
        default = nixpkgs.legacyPackages.${system}.callPackage ./nix/package.nix { };
      });

      homeManagerModules.default = { pkgs, ... }: {
        imports = [ ./nix/hm-module.nix ];
        services.wmhkmgr.package = nixpkgs.lib.mkDefault self.packages.${pkgs.system}.default;
      };
    };
}
