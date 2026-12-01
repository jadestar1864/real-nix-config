{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  home.packages = with pkgs; [
    element-desktop
    signal-desktop
    bitwarden-desktop # Password manager
    libreoffice # Office suite
    hunspell # Spellchecking for LibreOffice
    hunspellDicts.en_US
    audacity # Audio editor
  ];

  programs.zathura.enable = true;
  programs.mpv.enable = true;
}
