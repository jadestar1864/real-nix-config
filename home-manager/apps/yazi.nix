{config, ...}: {
  programs.yazi = {
    enable = !config.jadestar.minimal;
    shellWrapperName = "y";
  };
}
