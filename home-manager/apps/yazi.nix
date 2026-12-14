{
  config,
  pkgs,
  ...
}: {
  programs.yazi = {
    enable = !config.jadestar.minimal;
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
