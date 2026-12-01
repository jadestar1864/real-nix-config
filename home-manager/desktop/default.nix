{pkgs, ...}: {
  imports = [
    ./base.nix
    ./niri-config.nix
    ./rofi.nix
  ];

  home.packages = with pkgs; [
    wl-clipboard
  ];
}
