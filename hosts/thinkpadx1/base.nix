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
    mobile = true;
    useIwd = true;
  };

  time.timeZone = "America/Chicago";
  # Automatically detect timezone based on location via WiFi (SSID)
  services.geoclue2.enable = true;
  location.provider = "geoclue2";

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

  system.stateVersion = "26.05";
}
