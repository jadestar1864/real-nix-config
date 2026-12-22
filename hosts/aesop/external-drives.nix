{pkgs, ...}: {
  # External drives
  environment.systemPackages = [pkgs.mergerfs];

  fileSystems = {
    "/mnt/disk1" = {
      device = "/dev/disk/by-uuid/1722f8b6-6c01-4a05-86b5-52c55ffd59a6";
      fsType = "btrfs";
      options = [
        "compress-force=zstd"
        "noatime"
        "discard=async"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };

    "/mnt/disk2" = {
      device = "/dev/disk/by-uuid/7d805b08-88fe-4720-8a85-04323903172e";
      fsType = "ext4";
      options = [
        "noatime"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };

    "/data" = {
      device = "/mnt/disk1=RW,50G:/mnt/disk2=RW,100G";
      fsType = "fuse.mergerfs";
      depends = ["/mnt/disk1" "/mnt/disk2"];
      options = [
        "allow_other"
        "cache.files=off"
        "dropcacheonclose=false"
        "category.create=pfrd"
        "moveonenospc=true"
        "func.getattr=newest"
        "nofail"
        "x-systemd.device-timeout=30s"
      ];
    };
  };

}
