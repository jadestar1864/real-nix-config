{
  pkgs,
  lib,
  config,
  ...
}: {
  programs.fish.enable = true;
  home.shell.enableFishIntegration = true;

  programs.carapace.enable = true;
  programs.fzf.enable = true;
  programs.pay-respects.enable = true;
  programs.zoxide.enable = true;

  home.packages = with pkgs; [
    fastfetch
    wget
    curl
    less
    e2fsprogs
  ]
  ++ lib.lists.optionals (!config.jadestar.minimal) [
    pkgs.imagemagick
  ];
}
