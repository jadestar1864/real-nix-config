/*
  These options are shared with home-manager.
  You probably want to pass values of the NixOS configuration to the home-manager configuration in nixos/users.nix.
*/
{
  config,
  lib,
  ...
}: {
  options.jadestar = {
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
    mobile = lib.mkOption {
      description = "If enabled, host is mobile.";
      type = lib.types.bool;
      default = false;
    };
    gaming = lib.mkOption {
      description = "If enabled, gaming features are configured.";
      type = lib.types.bool;
      default = false;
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
    ];
  };
}
