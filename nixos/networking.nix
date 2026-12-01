{lib, ...}: {
  networking.wireless.iwd = {
    enable = lib.mkDefault false; # enabled only in corresponding device configs

    settings = {
      General = {
        Country = "US";
      };
    };
  };
}
