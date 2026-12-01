{inputs, ...}: {
  imports = [
    ./graphical.nix
    ./waybar.nix
    ./yazi.nix
    ./zen-browser.nix

    # Importing here because can't do it in the `lib.mkIf`s
    inputs.zen-browser.homeModules.beta
  ];
}
