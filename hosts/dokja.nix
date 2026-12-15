{
  config,
  lib,
  ...
}: {
  imports = [
    ../nixos
  ];

  jadestar = {
    configureFs = false;
    minimal = true;
    headless = true;
    useIwd = true;
  };

  home-manager.users.jaden = {
    imports = [
      ../homes/jaden.nix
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
  };

  systemd.network = {
    enable = true;
    networks = {
      "20-wan" = {
        matchConfig.Name = "ens3";
        address = [
          "167.71.116.104/20"
          "10.46.0.5/16"
        ];
        routes = [
          { Gateway = " 167.71.112.1"; }
        ];
        linkConfig.RequiredForOnline = "routable";
      };
      # DigitalOcean private networking
      "30-private" = {
        matchConfig.Name = "ens4";
        address = [
          "10.120.0.2/20"
        ];
        linkConfig.RequiredForOnline = "carrier";
      };
    };
  };

  # Wireguard server/hub configuration
  sops.secrets = {
    wg_private_key = {
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    teemo_preshared_key = {
      sopsFile = ../secrets/dokja-teemo.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    aesop_preshared_key = {
      sopsFile = ../secrets/aesop-dokja.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    asrock_preshared_key = {
      sopsFile = ../secrets/asrock-dokja.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    thinkpadx1_preshared_key = {
      sopsFile = ../secrets/dokja-thinkpadx1.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };
  systemd.network = {
    networks."50-wg0" = {
      matchConfig.Name = "wg0";
      networkConfig.IPv4Forwarding = true;
      address = ["10.169.0.1/32"];
    };

    netdevs."50-wg0" = {
      netdevConfig = {
        Kind = "wireguard";
        Name = "wg0";
      };

      wireguardConfig = {
        ListenPort = 51820;

        PrivateKeyFile = config.sops.secrets.wg_private_key.path;

        RouteTable = "main";
      };

      wireguardPeers = [
        {
          PublicKey = "nJhCcdB6Pzu7eZdNm195JICttp8btDcrIJtamyR+uGw=";
          PresharedKeyFile = config.sops.secrets.teemo_preshared_key.path;
          AllowedIPs = ["10.169.0.3/32"];
        }
        {
          PublicKey = "7YRBANxU4ZDUjWRKgDzSpQgY4QKIoKCh5tp1z+DpWkM=";
          PresharedKeyFile = config.sops.secrets.aesop_preshared_key.path;
          AllowedIPs = ["10.169.0.5/32"];
        }
        {
          PublicKey = "6hWlt5QltfIeh3xK0k2OH8YI75TSWz/j/Nxm5WsXMTg=";
          PresharedKeyFile = config.sops.secrets.thinkpadx1_preshared_key.path;
          AllowedIPs = ["10.169.1.3/32"];
        }
        {
          PublicKey = "Egn8g/Arb0OmOCih8EiyVAlTsXj5F6S//C8sn3ElaTE=";
          PresharedKeyFile = config.sops.secrets.asrock_preshared_key.path;
          AllowedIPs = ["10.169.1.1/32"];
        }
      ];
    };
  };

  # Fail2ban
  services.fail2ban.enable = true;

  system.stateVersion = "26.11";
}
