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
            modules = [../hosts/${name}];
          }
      );
    devices = {
      asrock = "x86_64-linux";
      aesop = "x86_64-linux";
      dokja = "x86_64-linux";
      teemo = "aarch64-linux";
      thinkpadx1 = "x86_64-linux";
    };
  in
    builtins.mapAttrs mkNixos devices;

  flake.homeConfigurations = let
    mkHomeConfig =
      system:
      baseFile:
      groupName:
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
            home = {
              deploymentType = "plain";
              stateVersion = lib.mkDefault "26.05";
            };
            programs.nh = {
              enable = true;
              clean = {
                enable = true;
                extraArgs = "--keep-since 20d --keep 20";
              };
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
      value = (mkHomeWithSystem ../homes/${user}.nix)
        // {
          jadestar = {
            headless = true;
            minimal = true;
          };
        };
    }) systemBaseHomeConfigs;
  in
  lib.mergeAttrsList [
    {
      "jaden@nebula-arcanum" = mkHomeConfig "aarch64-linux" ../homes/jaden-nebula-arcanum.nix "jaden";
      "ethan@nebula-arcanum" = mkHomeConfig "aarch64-linux" ../homes/ethan-nebula-arcanum.nix "ethan";
    }
    (mkUserConfigs "jaden")
    (mkUserConfigs "ethan")
  ];
}
