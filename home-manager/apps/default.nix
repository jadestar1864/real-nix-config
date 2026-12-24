{inputs, ...}: {
  imports = [
    ./gaming.nix
    ./graphical.nix
    ./mpv.nix
    ./waybar.nix
    ./yazi.nix
    ./zen-browser.nix

    # Importing here because can't do it in the `lib.mkIf`s
    inputs.zen-browser.homeModules.beta
  ];
}
