{
  config,
  lib,
  ...
}: {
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
    jadestar = {
      minimal = lib.mkOption {
        description = "If enabled, only a minimal set of applications is configured.";
        type = lib.types.bool;
        default = false;
      };
      headless = lib.mkOption {
        description = "If enabled, no graphical environment is configured.";
        type = lib.types.bool;
        default = false;
      };
      gaming = lib.mkOption {
        description = "If enabled, gaming features are configured.";
        type = lib.types.bool;
        default = false;
      };
      niriExtraConfig = lib.mkOption {
        description = "Extra configuration for niri.";
        type = lib.types.nullOr lib.types.str;
        default = null;
      };
    };
  };

  config = {
    assertions = [
      {
        assertion = config.jadestar.minimal -> config.jadestar.headless;
        message = "A non-headless system cannot be minimal";
      }
      {
        assertion = config.jadestar.gaming -> !config.jadestar.headless;
        message = "A headless system cannot have gaming features";
      }
      {
        assertion = config.home.hostName == null -> config.home.deploymentType == "plain";
        message = "Only plain home configs may have an unset hostName";
      }
    ];
  };
}
