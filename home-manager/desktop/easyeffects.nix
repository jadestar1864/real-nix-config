{
  config,
  pkgs,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.headless) (let
  easyeffects-presets-git = pkgs.stdenvNoCC.mkDerivation {
    pname = "easyeffects-presets-git";
    version = "0.0.0-1.1ac92c";

    src = pkgs.fetchFromGitHub {
      owner = "JackHack96";
      repo = "EasyEffects-Presets";
      rev = "1ac92c9be57bdfccec3fb9820924f9a870a9d56f";
      hash = "sha256-Nd4LOgiZyrrkXeWfpBfrEkZwJ+i/xVjg6EPNf/+sGjw=";
    };

    dontBuild = true;

    installPhase = ''
      mkdir -p $out/share/easyeffects/{output,irs}
      cp *.json $out/share/easyeffects/output/
      cp irs/*.irs $out/share/easyeffects/irs/
    '';
  };
in {
  services.easyeffects = {
    enable = true;
    preset = "Loudness+Autogain";
  };

  xdg.dataFile.easyeffects = {
    source = "${easyeffects-presets-git}/share/easyeffects";
    recursive = true;
  };
})
