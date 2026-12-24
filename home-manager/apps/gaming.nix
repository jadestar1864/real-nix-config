{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.jadestar.gaming {
  home.packages = with pkgs; [
    heroic
    prismlauncher
    r2modman
  ];
}
