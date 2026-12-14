{pkgs, ...}: {
  imports = [
    ./base.nix
    ./niri-config.nix
    ./rofi.nix
    ./swaybg.nix
  ];

  home.packages = with pkgs; [
    wl-clipboard
  ];
}
