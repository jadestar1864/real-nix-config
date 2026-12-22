{
  config,
  lib,
  ...
}: {
  imports = [
    ../../nixos
  ];

  jadestar = {
    configureFs = false;
    minimal = true;
    headless = true;
  };

  home-manager.users.jaden = {
    imports = [
      ../../homes/jaden.nix
    ];
  };

  users.users.jaden.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO+dwGmcQxU5Iw+u9RXguuf+v8yFMNjlTXolBOJaVZX8 "
  ];

  boot.loader = {
    systemd-boot.enable = lib.mkForce false;
    efi.canTouchEfiVariables = lib.mkForce false;
    grub = {
      enable = true;
      device = "/dev/vda";
    };
  };

  fileSystems = {
    "/" = {
      device = "/dev/vda2";
      fsType = "ext4";
    };
  };

  networking.hostName = "dokja";
  networking = {
    useDHCP = false;
    useNetworkd = true;
  };

  systemd.network = {
    enable = true;
    networks = {
      "20-wan" = {
        matchConfig.Name = "ens3";
        address = [
          "64.227.49.91/20"
          "10.46.0.5/16"
        ];
        routes = [
          { Gateway = "64.227.48.1"; }
        ];
        linkConfig.RequiredForOnline = "routable";
      };
      # DigitalOcean private networking
      "30-private" = {
        matchConfig.Name = "ens4";
        address = [
          "10.120.0.3/20"
        ];
        linkConfig.RequiredForOnline = "carrier";
      };
    };
  };

  # Fail2ban
  services.fail2ban.enable = true;

  system.stateVersion = "26.11";
}
