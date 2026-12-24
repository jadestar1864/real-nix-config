{
  imports = [
    ../../nixos
  ];

  home-manager.users.jaden = {
    imports = [
      ../../homes/jaden.nix
    ];
  };

  jadestar = {
    rootDevice = "/dev/md/root";
    gaming = true;
    displays = {
      main = {
        port = "DP-1";
        width = 3440;
        height = 1440;
        refreshRate = 160;
        posX = 1920;
        posY = 0;
        scale = "auto";
      };
      secondary = {
        port = "DP-2";
        width = 1920;
        height = 1080;
        refreshRate = 144;
        posX = 0;
        posY = 200;
      };
    };
  };

  time.timeZone = "America/Chicago";

  boot.swraid = {
    enable = true;
    mdadmConf = ''
      ARRAY /dev/md/root metadata=1.2 UUID=8630211e:6a5bacbf:a2b21064:32d3d204
      MAILADDR=pl@ceholder
    '';
  };

  networking.hostName = "asrock";
  systemd.network = {
    enable = true;
    networks = {
      "10-wan" = {
        matchConfig.Name = "enp6s0";
        address = ["192.168.1.5/24"];
        routes = [{Gateway = "192.168.1.1";}];
        linkConfig.RequiredForOnline = "routable";
      };
    };
  };

  programs.gamemode.settings = {
    gpu = {
      apply_gpu_optimisations = "accept-responsibility";
      gpu_device = 1;
      amd_performance_level = "auto";
    };
  };

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  system.stateVersion = "26.11";
}
