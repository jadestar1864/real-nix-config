{pkgs, ...}: {
  imports = [
    ../../nixos
  ];

  jadestar = {
    encryption = false;
    minimal = true;
    headless = true;
  };

  home-manager.users.jaden.imports = [
    ../../homes/jaden.nix
  ];

  networking = {
    hostName = "aesop";
    useDHCP = false;
  };

  # Network interface
  systemd.network = {
    enable = true;
    networks."10-wan" = {
      matchConfig.Name = "enp1s0";
      address = ["192.168.1.4/24"];
      routes = [{Gateway = "192.168.1.1";}];
      linkConfig.RequiredForOnline = "routable";
    };
  };

  # Graphics
  hardware = {
    graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-media-driver
        vpl-gpu-rt
        intel-compute-runtime
      ];
    };

    enableRedistributableFirmware = true;
  };

  boot.kernelParams = [
    "i915.force_probe=46d2"
    "i915.enable_guc=3"
  ];

  environment.sessionVariables.LIBVA_DRIVER_NAME = "iHD";

  system.stateVersion = "26.11";
}
