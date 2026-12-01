# Flake attribute defined in flake/packages.nix
{
  lib,
  pkgs,
  config,
  modulesPath,
  ...
}: let
  linux-sp11 = pkgs.callPackage ./packages/linux-sp11 {};
  linuxPackages_sp11 = lib.recurseIntoAttrs (pkgs.linuxPackagesFor linux-sp11);
in {
  imports = [
    (modulesPath + "/installer/cd-dvd/installation-cd-minimal.nix")
  ];

  boot.kernelPackages = linuxPackages_sp11;

  hardware.deviceTree = {
    enable = true;
    name = "qcom/x1e80100-microsoft-denali-oled.dtb";
  };

  hardware.firmware = [(pkgs.callPackage ./packages/sp11-firmware {})];

  boot.supportedFilesystems.zfs = lib.mkForce false;
  hardware.enableAllHardware = lib.mkForce false; # Missing kernel modules in the jhovold kernel
  boot.crashDump.enable = lib.mkForce false;
  services.tlp.enable = false;
  services.iptsd.enable = true;
  hardware.sensor.iio.enable = true;

  networking.wireless.enable = lib.mkForce false;

  networking.wireless.iwd = {
    enable = true;
    settings = {
      # Bug workaround: https://bugzilla.kernel.org/show_bug.cgi?id=218733
      General.ControlPortOverNL80211 = false;
    };
  };

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="net", KERNELS=="0006:01:00.0", \
      RUN+="${pkgs.iproute2}/bin/ip link set dev wlP6p1s0 address 90:C4:29:8D:21:E1"
  '';

  boot.initrd.includeDefaultModules = false;
  boot.initrd.availableKernelModules = [
    # List of modules from:
    # https://github.com/dwhinham/linux-surface-pro-11/blob/main/build.sh
    "tcsrcc-x1e80100"
    "phy-qcom-qmp-pcie"
    "phy-qcom-qmp-usb"
    "phy-qcom-qmp-usbc"
    "phy-qcom-eusb2-repeater"
    "phy-snps-eusb2"
    "phy-qcom-qmp-combo"
    "surface-hid"
    "surface-aggregator"
    "surface-aggregator-registry"
    "surface-aggregator-hub"

    # Without these, the NVMe drive won't be detected on boot.
    "nvme"
    "nvmem_qcom_spmi_sdam"

    # additional stuff necessary to boot off USB for the installer
    # and if the initrd (i.e. stage 1) goes wrong
    "usb-storage"
    "xhci-plat-hcd"
    "usbhid"
    "hid_generic"
    "hid_microsoft"
  ];

  boot.initrd.kernelModules = [
    # For LVM.
    "dm_mod"
  ];

  boot.kernelParams = [
    "mem_sleep_default=deep"
    "clk_ignore_unused"
    "pd_ignore_unused"
  ];

  isoImage.contents = [
    {
      source = "${config.hardware.deviceTree.kernelPackage}/dtbs";
      target = "/boot/dtbs/${config.hardware.deviceTree.kernelPackage.modDirVersion}";
    }
  ];

  # nixos-minimal-25.11.20250924.e643668-surface-pro-11
  image.baseName = lib.mkForce "nixos${
    lib.optionalString (config.isoImage.edition != "") "-${config.isoImage.edition}"
  }-${config.system.nixos.label}-surface-pro-11";
}
