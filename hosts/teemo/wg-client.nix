{config, ...}: {
  sops.secrets = {
    wg_private_key = {
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };

    wg_preshared_key = {
      sopsFile = ../../secrets/dokja-teemo.yaml;
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };

  environment.systemPackages = [pkgs.wireguard-tools];
  
  systemd.network = {
    networks = {    
      "50-wg0" = {
        matchConfig.Name = "wg0";
        address = ["10.169.0.2/32"];
      };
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
          AllowedIPs = ["10.169.0.0/24" "10.169.1.0/24"];
          Endpoint = "64.227.49.91:51820";
          PersistentKeepalive = 25;
        }
      ];
    };
  };

  # Add wg0 to "internal" zone to allow SSH
  services.firewalld.zones.internal = {
    interfaces = ["wg0"];
    services = ["ssh"];
  };
}
