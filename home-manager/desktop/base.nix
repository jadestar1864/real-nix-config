{
  config,
  lib,
  pkgs,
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
    # Remember clipboard history even when windows are closed
    cliphist.enable = true;
  };

  home.packages = with pkgs; [
    rofi-bluetooth
    wl-clipboard
  ];

  programs = {
    foot = {
      enable = true;
      server.enable = true;
    };
    swaylock.enable = true;
  };
}
