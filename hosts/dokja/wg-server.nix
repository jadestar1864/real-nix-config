{
  config,
  pkgs,
  ...
}: {
  sops.secrets = {
    wg_private_key = {
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    aesop_preshared_key = {
      sopsFile = ../../secrets/aesop-dokja.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    teemo_preshared_key = {
      sopsFile = ../../secrets/dokja-teemo.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
    thinkpadx1_preshared_key = {
      sopsFile = ../../secrets/dokja-thinkpadx1.yaml;
      key = "wg_preshared_key";
      mode = "640";
      owner = "systemd-network";
      group = "systemd-network";
    };
  };

  services.firewalld.zones = {
    internal = {
      # Add wg0 to the internal zone
      interfaces = ["wg0"];
      # Allow forwarding in the internal zone to allow peers to talk to each other
      forward = true;
    };
    public.ports = [
      {port = 51820; protocol = "udp";}
    ];
  };

  environment.systemPackages = [pkgs.wireguard-tools];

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
          PublicKey = "eWC0TY4D2YufCAnFuxmqNxH71t94ra4cli8RNBQor1E=";
          PresharedKeyFile = config.sops.secrets.teemo_preshared_key.path;
          AllowedIPs = ["10.169.0.2/32"];
        }
        {
          PublicKey = "4SNyfNkMZv+FSPXeZdZuwD//nEXTCsOKUP0uVFReBR8=";
          PresharedKeyFile = config.sops.secrets.thinkpadx1_preshared_key.path;
          AllowedIPs = ["10.169.1.1/32"];
        }
        {
          PublicKey = "2C2rqyy8fi/YwA3oEEJJ52djBpo6oSabJvmW7vkHNkE=";
          PresharedKeyFile = config.sops.secrets.aesop_preshared_key.path;
          AllowedIPs = ["10.169.2.1/32"];
        }
      ];
    };
  };
}
