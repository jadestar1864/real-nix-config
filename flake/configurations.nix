{
  inputs,
  self,
  withSystem,
  ...
}: {
  flake.nixosConfigurations = let
    mkSpecialArgs = ctx: {
      inherit inputs self;
      inherit (ctx) inputs' self' system;
      pkgsFlake = ctx.pkgs;
    };
    mkNixos = name: system:
      withSystem system (
        ctx:
          inputs.nixpkgs.lib.nixosSystem {
            specialArgs = mkSpecialArgs ctx;
            modules = [../hosts/${name}.nix];
          }
      );
    devices = {
      thinkpadx1 = "x86_64-linux";
    };
  in
    builtins.mapAttrs mkNixos devices;
}
