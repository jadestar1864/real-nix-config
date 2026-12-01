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
  };

  config = {
    assertions = [
      {
        assertion = config.jadestar.minimal -> config.jadestar.headless;
        message = "A non-headless system cannot be minimal";
      }
    ];
  };
}
