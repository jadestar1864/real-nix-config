/*
  With admin privileges, you have to add "/home/(home.username)/.nix-profile/bin/fish"
  to `/etc/shells` then run `chsh -s /home/(home.username)/.nix-profile/bin/fish`.
*/
{
  home = {
    hostName = "nebula-arcanum";
    deploymentType = "plain";
    stateVersion = "26.11";
  };

  jadestar = {
    mobile = true;
    displays = {
      port = "eDP-1";
      width = 2880;
      height = 1920;
      refreshRate = 120;
      posX = 0;
      posY = 0;
    };
  };

  targets.genericLinux.enable = true;

  programs.swaylock.package = null;

  jadestar.niriExtraConfig = ''
    output "eDP-1" {
      mode "2880x1920@120.000"
    }
  '';
}
