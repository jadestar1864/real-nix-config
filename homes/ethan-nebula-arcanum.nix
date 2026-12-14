{
  imports = [
    ./ethan.nix
  ];

  home = {
    hostName = "nebula-arcanum";
    groupName = "ethan";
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
