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
    useIwd = lib.mkEnableOption "iwd as wifi backend.";
    allowedTCPPorts = lib.mkOption {
      description = "TCP ports to open in firewalld";
      type = lib.types.listOf lib.types.port;
      default = [];
    };
    allowedUDPPorts = lib.mkOption {
      description = "UDP ports to open in firewalld";
      type = lib.types.listOf lib.types.port;
      default = [];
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
