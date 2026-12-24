{
  config,
  inputs,
  inputs',
  lib,
  self,
  self',
  system,
  ...
}: {
  imports = [inputs.home-manager.nixosModules.home-manager];

  /*
    Default shell I like to use
  */
  programs.fish.enable = true;

  users = {
    mutableUsers = false;
    groups.users.gid = 100;
    users = {
      jaden = {
        uid = 1000;
        isNormalUser = true;
        extraGroups = [
          "plugdev"
          "wheel"
          "video"
        ];
        hashedPassword = "$6$ALxBigY4rcKutyZ8$92n9UT.QelEU3gIiYy//2Lm2q3No2P5Z78K18OWkK02UNeIoc8fs6uy0x1iCKgaVyvn4..lP2eDb6sGDkEIaU0";
        shell = config.home-manager.users.jaden.programs.fish.package;
      };
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {inherit inputs self inputs' self' system;};
    backupFileExtension = "hmbackup"; # rename existing conflicting files when activating home-manager
    users = {
      # TODO: Replicate for ethan user
      jaden = {
        home = {
          hostName = config.networking.hostName;
          groupName = "users";
          deploymentType = "nixos";
          stateVersion = config.system.stateVersion;
        };
        jadestar = {
          minimal = config.jadestar.minimal;
          headless = config.jadestar.headless;
          mobile = config.jadestar.mobile;
          gaming = config.jadestar.gaming;
          displays = config.jadestar.displays;
        };
        programs.ssh.package = lib.mkForce config.programs.ssh.package; # ensure home uses same SSH as system
      };
    };
  };
}
