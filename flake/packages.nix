{
  inputs,
  withSystem,
  ...
}: {
  flake.packages.aarch64-linux = withSystem "aarch64-linux" (
    {pkgs, ...}: {
      linux-sp11 = pkgs.callPackage ../packages/linux-sp11 {};
      sp11-firmware = pkgs.callPackage ../packages/sp11-firmware {};
      sp11-installer-iso = let
        installer-system = inputs.nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          modules = [../sp11-installer-iso.nix];
          inherit pkgs;
        };
      in
        installer-system.config.system.build.isoImage;
    }
  );
}
