{
  lib,
  pkgs,
  ...
}: {
  # Localization
  i18n.defaultLocale = "en_US.UTF-8";

  time.timeZone = lib.mkDefault "Etc/UTC";

  # Bootloader
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 16;
    };
    efi.canTouchEfiVariables = true;
    timeout = 3; # instead of 5 to make booting a little quicker
  };

  # Use latest linux kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Use zram
  zramSwap.enable = true;

  environment.systemPackages = with pkgs; [
    helix
  ];

  programs = {
    git.enable = true;

    /*
    Allows running unpatched (prebuilt) binaries on NixOS.

    See https://github.com/Mic92/nix-ld
    */
    nix-ld.enable = true;

    # Remember to update changes here for plain homes in flake/configurations.nix
    nh = {
      enable = true;
      clean = {
        enable = true;
        extraArgs = "--keep-since 20d --keep 20";
      };
    };
  };

  systemd.oomd = {
    enable = true;
    enableRootSlice = true;
    enableUserSlices = true;
  };

  security.sudo.execWheelOnly = true;
}
