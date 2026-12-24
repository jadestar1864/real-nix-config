{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  services.polkit-gnome.enable = lib.mkForce false;
  services.hyprpolkitagent.enable = true;

  programs.hyprland-qt-support.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    systemd = {
      enable = true;
      enableXdgAutostart = true;
    };
    xwayland.enable = true;
    # Use same one as NixOS module
    package = lib.mkIf (config.home.deploymentType == "nixos") null;
    portalPackage = lib.mkIf (config.home.deploymentType == "nixos") null;
  };

  home.packages = with pkgs; [
    grim
    slurp
    swappy
  ];
}
