{
  config,
  pkgs,
  ...
}: {
  hardware.facter = {
    enable = true;
    reportPath = ../facter/${config.networking.hostName}.json;
    detected.dhcp.enable = false;
  };

  # Enable smartcard daemon
  services.pcscd.enable = true;
  services.udev.packages = [pkgs.yubikey-personalization];
}
