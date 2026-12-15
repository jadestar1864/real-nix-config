{config, ...}: {
  networking.wireless.iwd = {
    enable = config.jadestar.useIwd; # enabled only in corresponding device configs

    settings = {
      General = {
        Country = "US";
      };
    };
  };

  # Use systemd-resolved for DNS
  services.resolved.enable = true;
}
