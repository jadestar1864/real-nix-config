{pkgs, ...}: {
  programs.gpg.enable = true;

  services.gpg-agent = {
    enable = true;
    enableScDaemon = true;
    pinentry.package = pkgs.pinentry-curses;
  };
}
