{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.minimal) {
  programs.yazi = {
    enable = true;
    shellWrapperName = "y";
    extraPackages = with pkgs; [
      jq
      ffmpeg
      p7zip
      ripgrep
      fd
    ];
  };
}
