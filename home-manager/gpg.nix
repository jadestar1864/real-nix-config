{
  pkgs,
  lib,
  ...
}: {
  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    enableScDaemon = true;
    pinentry.package = lib.mkDefault pkgs.pinentry-curses;
  };
}
