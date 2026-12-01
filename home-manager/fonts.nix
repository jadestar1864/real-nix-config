{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  home.packages = with pkgs; [
    fira-mono
    source-sans-pro
    source-serif-pro
    font-awesome
    noto-fonts-color-emoji
    nerd-fonts.symbols-only
  ];

  fonts.fontconfig = {
    enable = true;
    defaultFonts = {
      monospace = [ "Fira Mono" ];
      serif = [ "Source Serif Pro" ];
      sansSerif = [ "Source Sans Pro" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
