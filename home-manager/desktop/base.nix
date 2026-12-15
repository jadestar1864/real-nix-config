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
    polkit-gnome = {
      enable = true;
      package = pkgs.pinentry-gnome3;
    };
    swayidle.enable = true;
    gpg-agent.pinentry.package = config.services.polkit-gnome.package;
    # Remember clipboard history even when windows are closed
    cliphist.enable = true;
  };

  home.packages = with pkgs; [
    gcr_3 # For pinentry-gnome3 to work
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
