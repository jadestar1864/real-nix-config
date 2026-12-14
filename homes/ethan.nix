{pkgs, ...}: {
  imports = [
    ../home-manager
  ];

  home.username = "ethan";

  home.packages = with pkgs; [
    bambu-studio
    thunderbird
  ];
}
