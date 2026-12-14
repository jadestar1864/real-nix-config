{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) (let
  rofi-themes-collection-git = pkgs.stdenvNoCC.mkDerivation {
    pname = "rofi-themes-collection-git";
    version = "0.0.0-1.911cc27";

    src = pkgs.fetchFromGitHub {
      owner = "newmanls";
      repo = "rofi-themes-collection";
      rev = "911cc27afe9c66d7e2cb06a47c905d046ea3dfd2";
      hash = "sha256-YdsuzmpU/fokvF1/vKuiK/eOLFGfhJcFu8HvUIqx9Ao=";
    };

    dontBuild = true;

    installPhase = ''
      mkdir -p $out/share/rofi
      cp -r themes $out/share/rofi/themes
    '';
  };
in {
  programs.rofi.enable = true;
  xdg.systemDirs.data = ["${rofi-themes-collection-git}/share"];
})
