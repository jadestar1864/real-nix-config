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

  flake.homeConfigurations = let
    mkHomeConfig =
      system:
      baseFile:
      withSystem system (
      ctx:
      inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = ctx.pkgs;
        extraSpecialArgs = {
          inherit inputs self;
          inherit (ctx) inputs' self' system;
        };
        # Only configuring via whole files for now
        # TODO: make generic to boot niri via systemd as default for plain home deployments
        modules = [
          baseFile

          inputs.sops-nix.homeManagerModules.sops
        ];
      }
    );
  in builtins.listToAttrs [
    {
      name = "jaden@nebula-arcanum";
      value = mkHomeConfig "aarch64-linux" ../homes/jaden-nebula-arcanum.nix;
    }
    {
      name = "ethan@nebula-arcanum";
      value = mkHomeConfig "aarch64-linux" ../homes/ethan-nebula-arcanum.nix;
    }
  ];
}
