/*
  With admin privileges, you have to add "/home/(home.username)/.nix-profile/bin/fish"
  to `/etc/shells` then run `chsh -s /home/(home.username)/.nix-profile/bin/fish`.
*/
{
  config,
  lib,
  pkgs,
  ...
}: {
  imports = [
    ./jaden.nix
  ];

  home = {
    hostName = "nebula-arcanum";
    groupName = "jaden";
    deploymentType = "plain";
    stateVersion = "26.11";
  };

  targets.genericLinux.enable = true;

  jadestar.niriExtraConfig = ''
    output "eDP-1" {
      mode "2880x1920@120.000"
    }
  '';
}
