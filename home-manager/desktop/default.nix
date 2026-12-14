{pkgs, ...}: {
  imports = [
    ./base.nix
    ./easyeffects.nix
    ./mime-types.nix
    ./niri-config.nix
    ./rofi.nix
    ./swaybg.nix
  ];

  home.packages = with pkgs; [
    wl-clipboard
  ];
}
