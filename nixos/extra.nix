{
  config,
  pkgs,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.minimal) {
  boot.binfmt.emulatedSystems =
    (lib.lists.optional (pkgs.stdenv.hostPlatform.system != "x86_64-linux") "x86_64-linux")
    ++ (lib.lists.optional (pkgs.stdenv.hostPlatform.system != "aarch64-linux") "aarch64-linux");

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
    defaultNetwork.settings = {
      dns_enabled = true;
      network_interface = "br-podman"; # bridge device interface name
    };
    /*
      - runs `podman system prune -f` weekly, pruning dangling data
      - dangling images: untagged images
      - untagged images are created e.g. when pulling a new xyz:latest image
      - the previous "latest" image is now untagged, if it's unused it's dangling and will be pruned
      - still tagged unused images won't be removed automatically
      - manually run `podman system prune --all` for that
    */
    autoPrune.enable = true;
    /*
      - gVisor provides an alternative OCI container runtime `runsc`
      - provides better isolation through sandboxing
      - this allows use with the Podman command line
      - use with Podman through the `--runtime runsc` option
      - by default, gVisor uses systrap as platform for handling syscalls
        - if available and not running nested virtualization, kvm is much faster
        - `sudo podman run -it --rm --runtime runsc --runtime-flag "platform=kvm" alpine`
      - only rootful is officially supported, but there seems to be a workaround
        - `podman run -it --rm --runtime runsc --runtime-flag ignore-cgroups alpine`
        - see also https://github.com/google/gvisor/issues/311
    */
    extraPackages = [
      pkgs.gvisor
    ];
  };

  # install podman-compose here rather than in home-manager so it's together with the podman setup
  environment.systemPackages = [ pkgs.podman-compose ];

  virtualisation.containers = {
    containersConf.settings = {
      network = {
        network_backend = "netavark";
        firewall_driver = "nftables"; # force Podman to use nftables for firewall settings
      };
    };

    /*
      - note: `virtualisation.containers.enable` is set by the Podman module automatically
      - these are registries that are checked when an image is given without registry
      - Docker by default only checks docker.io, Podman also checks quay.io
      - this is annoying: e.g. when I enter "alpine" I just want the image from the Docker Hub library,
        but Podman asks me what registry to use
      - in code I prefer to give the fully-qualified image names anyway, but on the CLI I want the
        default Docker behavior for quick usage of Docker Hub images
    */
    registries.settings = {
      registries.search = {
        registries = ["docker.io"];
      };
    };
  };
}
