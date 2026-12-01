{pkgs, ...}: {
  imports = [
    ../nixos
  ];

  home-manager.users.jaden = {
    imports = [
      ../homes/jaden.nix
    ];
  };

  networking.hostName = "thinkpadx1";
  networking.wireless.iwd.enable = true;
  systemd.network = {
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
    package = pkgs.mullvad-vpn;
  };

  system.stateVersion = "26.05";
}
