{
  config,
  lib,
  ...
}: {
  imports = [../nixos/shared-options.nix];

  options = {
    home = {
      deploymentType = lib.mkOption {
        description = "In what type of deployment this home-manager config is used.";
        type = lib.types.enum [
          "nixos"
          "plain"
        ];
      };
      groupName = lib.mkOption {
        description = "The primary group of the user.";
        type = lib.types.str;
      };
      hostName = lib.mkOption {
        description = "The hostname of the system.";
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
  };

  config = {
    assertions = [
      {
        assertion = config.home.hostName == null -> config.home.deploymentType == "plain";
        message = "Only plain home configs may have an unset hostName";
      }
    ];
  };
}
