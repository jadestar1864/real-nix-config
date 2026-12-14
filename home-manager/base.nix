{
  inputs,
  config,
  pkgs,
  ...
 }: {
  programs.home-manager.enable = true;
  systemd.user.startServices = "sd-switch";
  home.homeDirectory = "/home/${config.home.username}";

  /*
  `nixpkgs` itself is set automatically in the registry on the NixOS level by
  `nixpkgs.flake.setFlakeRegistry`, but we set it here on the home-manager level again so it's
  available on non-NixOS as well.

  Note that this leads to the system closure depending on the nixpkgs sources. The current version
  of those would be downloaded anyway as soon as running a nix command using them, potentially
  every time again if a commit has been added inbetween invocations, so pinning the registry
  is still a space saver in most situations. But on devices that don't need Nix commands, this
  could increase the system closure size unnecessarily.
  */
  nix.registry = {
    nixpkgs.flake = inputs.nixpkgs;
    nixpkgs-unstable.flake = inputs.nixpkgs-unstable;
    config.flake = inputs.self;
  };

  home.packages = with pkgs; [
    yubikey-manager # ykman for managing yubikeys
    unstable.yubioath-flutter
  ]; 

  xdg.enable = true;
  home.preferXdgDirectories = true;
}
