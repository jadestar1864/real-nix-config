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
    gimp # Image editor
    inkscape
    libreoffice # Office suite
    hunspell # Spellchecking for LibreOffice
    hunspellDicts.en_US
    audacity # Audio editor
    freetube
    pwvucontrol # Volume control
    pkgs.unstable.freecad
    pkgs.unstable.openscad-unstable # Code-based 3D CAD software
    pkgs.unstable.orca-slicer # Slicer for 3D printing
  ]
  # Some packages aren't available for aarch64-linux specifically
  ++ (
    lib.optionals (pkgs.stdenv.hostPlatform.system != "aarch64-linux")
    [
      tutanota-desktop
      discord
    ]);

  programs = {
    zathura.enable = true;
    mpv.enable = true;
    feh = {
      enable = true;
      package = pkgs.feh;
    };
  };

  xdg.configFile."feh/themes".text = ''
    feh --conversion-timeout 3 --draw-filename --scale-down --info "identify -format 'Size: %wx%h' %F" \
    --fontpath ${pkgs.source-sans}/share/fonts/truetype --font "SourceSans3-Regular/14"

    default
  '';

  services.network-manager-applet.enable = true;
}
