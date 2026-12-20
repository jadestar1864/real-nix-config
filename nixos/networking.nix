{config, ...}: {
  networking.wireless.iwd = {
    enable = config.jadestar.useIwd; # enabled only in corresponding device configs

    settings = {
      General = {
        Country = "US";
      };
    };
  };

  # Preferred DNS
  networking.nameservers = [
    "9.9.9.9"
    "149.112.112.112"
    "1.1.1.1"
    "1.0.0.1"
  ];

  # Use systemd-resolved for DNS
  services.resolved.enable = true;

  # Firewall
  services.firewalld = {
    enable = true;
    zones.public.ports = builtins.concatLists [
      (map (port: {inherit port; protocol = "tcp";}) config.jadestar.allowedTCPPorts)
      (map (port: {inherit port; protocol = "udp";}) config.jadestar.allowedUDPPorts)
    ];
  };
  networking = {
    nftables.enable = true;
    firewall.enable = false;
  };
}
