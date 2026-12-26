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

  home.pointerCursor = {
    enable = true;
    name = "phinger-cursors-dark";
    package = pkgs.phinger-cursors;
    size = 32;
    gtk.enable = true;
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
