{
  config,
  lib,
  ...
}: {
  options.jadestar = {
    configureFs = lib.mkOption {
      description = "Whether to populate the `fileSystems` option.";
      type = lib.types.bool;
      default = true;
    };
    encryption = lib.mkOption {
      description = "Whether to enable device encryption.";
      type = lib.types.bool;
      default = true;
    };
    rootDevice = lib.mkOption {
      description = "The device to use on boot";
      type = lib.types.str;
      default = "/dev/disk/by-partlabel/main";
    };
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
    useIwd = lib.mkEnableOption "iwd as wifi backend.";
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
