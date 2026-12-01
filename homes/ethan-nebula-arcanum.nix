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
}
