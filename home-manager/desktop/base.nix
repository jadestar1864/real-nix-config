{
  config,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

  services = {
    mako.enable = true;
    polkit-gnome.enable = true;
    swayidle.enable = true;
  };

  programs = {
    foot = {
      enable = true;
      server.enable = true;
    };
    swaylock.enable = true;
  };
}
