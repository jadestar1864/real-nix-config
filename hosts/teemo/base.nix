/*
  Raspberry Pi 4B using UEFI firmware at https://github.com/pftf/RPi4 @ v1.54-rc
  Using latest linux kernel because of nixos/base.nix
*/
{
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ../../nixos

    inputs.nixos-hardware.nixosModules.raspberry-pi-4
  ]; 

  jadestar = {
    configureFs = false;
    minimal = true;
    headless = true;
  };

  fileSystems = {
    "/boot" = {
      device = "/dev/disk/by-partlabel/boot";
      fsType = "vfat";
      options = [
        "umask=0077"
      ];
    };
    "/" = {
      device = "/dev/disk/by-partlabel/main";
      fsType = "ext4";
    };
  };

  home-manager.users.jaden = {
    imports = [
      ../../homes/jaden.nix
    ];
  };

  users.users.jaden.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAM6eUja2biLRc+gobmwddJb35DEVX5G96hQDQEij13C "
  ];

  environment.systemPackages = with pkgs; [
    libraspberrypi
    raspberrypi-eeprom
  ];

  boot = {
    # Use systemd-boot
    loader.generic-extlinux-compatible.enable = false;
    # Needed to detect USB on boot
    initrd.availableKernelModules = ["uas"];
    blacklistedKernelModules = [
      # Disable wifi
      "brcmfmac"
      "brcmutil"
      # Disable bluetooth
      "btbmc"
      "hci_uart"
    ];
  };

  hardware.raspberry-pi."4" = {
    gpio.enable = true;
  };

  networking.hostName = "teemo";
  networking = {
    useDHCP = false;
    useNetworkd = true;
  };
  systemd.network = {
    enable = true;
    networks = {
      "20-wan" = {
        matchConfig.Name = "enabcm6e4ei0";
        address = ["192.168.1.3/24"];
        routes = [
          {Gateway = "192.168.1.1";}
        ];
        linkConfig.RequiredForOnline = "routable";
      };
    };
  };

  # Enable service for fan case
  services.hardware.argonone.enable = true;

  system.stateVersion = "26.11";
}
