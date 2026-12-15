/*
Assumptions:
- There is an SSD to run TRIM on
- EFI boot partition with partition label "boot"
- unencrypted partition labeled "main" or LUKS device labeled "main"
- main contains btrfs filesystem with expected subvolumes
- swapfile at /swap/swapfile
*/
{
  lib,
  config,
  ...
}:
lib.mkIf config.jadestar.configureFs {
  services.fstrim.enable = true;

  virtualisation.docker.storageDriver = "btrfs";

  boot.initrd.luks.devices = lib.mkIf config.jadestar.encryption {
    "main" = {
      device = "/dev/disk/by-partlabel/main";
      allowDiscards = true;
    };
  };

  fileSystems = let
    main =
      if config.jadestar.encryption
      then "/dev/mapper/main"
      else "/dev/disk/by-partlabel/main";
  in {
    # EFI boot partition (ESP) with bootloader and kernels
    "/boot" = {
      device = "/dev/disk/by-partlabel/boot";
      fsType = "vfat";
      options = [
        "umask=0077"
      ];
    };

    "/" = {
      device = main;
      fsType = "btrfs";
      options = [
        "compress-force=zstd"
        "noatime"
        "subvol=@"
      ];
    };

    "/home" = {
      device = main;
      fsType = "btrfs";
      options = [
        "compress-force=zstd"
        "noatime"
        "subvol=@home"
      ];
    };

    "/nix" = {
      device = main;
      fsType = "btrfs";
      options = [
        "compress-force=zstd"
        "noatime"
        "subvol=@nix"
      ];
    };

    "/swap" = {
      device = main;
      fsType = "btrfs";
      # Typically don't want compression but mount options are for the whole filesystem so it doesn't matter
      # Don't want mount order to mess up other subvolumes
      # COW and compression are disabled by `btrfs filesystem mkswapfile` anyway
      options = [
        "compress-force=zstd"
        "noatime"
        "subvol=@swap"
      ];
    };
  };

  swapDevices = [{device = "/swap/swapfile";}];
}
