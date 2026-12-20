{config, ...}: {
  imports = [
    ../../nixos
  ];

  home-manager.users.jaden = {
    imports = [
      ../../homes/jaden.nix
    ];
  };

  jadestar = {
    mobile = true;
    useIwd = true;
  };

  networking.hostName = "thinkpadx1";
  systemd.network = {
    enable = true;
    networks = {
      "20-wan" = {
        matchConfig.Name = "wlan0";
        DHCP = "yes";
        networkConfig = {
          IPv6PrivacyExtensions = true;
          IgnoreCarrierLoss = "3s";
        };
      };
    };
  };

  services.mullvad-vpn = {
    enable = true;
    gui.enable = true;
  };

  sops.secrets = {
    wg_private_key = {
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    wg_preshared_key = {
      sopsFile = ../../secrets/dokja-thinkpadx1.yaml;
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };

  systemd.network = {
    networks."50-wg0" = {
      matchConfig.Name = "wg0";

      address = ["10.169.1.1/32"];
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
          PublicKey = "KXkoGa+awTJoOxVlFwdiREpGWExPxY3LUnh1pVWMyAo=";
          PresharedKeyFile = config.sops.secrets.wg_preshared_key.path;
          AllowedIPs = ["10.169.0.0/24" "10.169.2.0/24"];
          Endpoint = "64.227.49.91:51820";
          PersistentKeepalive = 25;
        }
      ];
    };
  };

  system.stateVersion = "26.05";
}
