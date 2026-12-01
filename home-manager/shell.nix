{pkgs, ...}: {
  programs.nushell.enable = true;
  home.shell.enableNushellIntegration = true;

  programs.carapace.enable = true;
  programs.fzf.enable = true;
  programs.pay-respects.enable = true;
  programs.zoxide.enable = true;

  home.packages = with pkgs; [
    fastfetch
    wget
    curl
  ];
}
