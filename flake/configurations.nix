{
  lib,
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
          {
            jadestar = {
              headless = true;
              minimal = true;
            };
            home = {
              deploymentType = "plain";
              groupName = "jaden";
              stateVersion = "26.05";
            };
          }
          inputs.sops-nix.homeManagerModules.sops
        ];
      }
    );
    /*
      Basic plain home-manager configs for usage through nixd for autocomplete.
    */
    systemBaseHomeConfigs = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] mkHomeConfig;
    mkUserConfigs = user: lib.mapAttrs' (system: mkHomeWithSystem: {
      name = "base-${user}-${system}";
      value = mkHomeWithSystem ../homes/${user}.nix;
    }) systemBaseHomeConfigs;
  in lib.mergeAttrsList [
    (builtins.listToAttrs [
      {
        name = "jaden@nebula-arcanum";
        value = mkHomeConfig "aarch64-linux" ../homes/jaden-nebula-arcanum.nix;
      }
      {
        name = "ethan@nebula-arcanum";
        value = mkHomeConfig "aarch64-linux" ../homes/ethan-nebula-arcanum.nix;
      }
    ])
    (mkUserConfigs "jaden")
    (mkUserConfigs "ethan")
  ];
}
