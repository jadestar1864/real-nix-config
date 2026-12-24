{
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
    useIwd = lib.mkEnableOption "iwd as wifi backend.";
  };
}
