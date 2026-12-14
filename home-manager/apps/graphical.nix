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
    freetube
    pavucontrol # Volume control
  ]
  # Some packages aren't available for aarch64-linux specifically
  ++ (
    lib.optionals (pkgs.stdenv.hostPlatform.system != "aarch64-linux")
    [
      tutanota-desktop
      discord
    ]);

  programs.zathura.enable = true;
  programs.mpv.enable = true;
}
