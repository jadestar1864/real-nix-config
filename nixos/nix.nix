# configuration for nixpkgs
{
  lib,
  pkgsFlake,
  pkgs,
  inputs,
  ...
}: {
  /*
  This module disables the default nixpkgs module, lets you set `pkgs` directly only, makes the other
  nixpkgs.* options read-only and provides them based on the supplied `pkgs` argument.

  So this module is also what provides `nixpkgs.stdenv.hostPlatform` for my configs.
  */
  imports = [inputs.nixpkgs.nixosModules.readOnlyPkgs];

  /*
  eval-config.nix (in nixpkgs), which is used by Colmena, tries to set `nixpkgs.system`, which fails
  because `readOnlyPkgs` doesn't define this deprecated option.

  As a workaraound we define this dummy option. So defining `nixpkgs.system` is allowed, but any
  definition is overwritten through `mkForce` with a `throw` so it can't be accessed by accident.
  */
  options.nixpkgs.system = lib.mkOption {
    type = lib.types.uniq lib.types.raw;
    default = lib.mkForce (throw "nixpkgs.system is deprecated, this only a placeholder!");
  };

  config = {
    nix = {
      # Use Lix.
      # this is complemented by an overlay defined in /flake/base.nix
      package = pkgs.lixPackageSets.stable.lix;

      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;

        /*
        This prevents outputs and dependencies of stuff in the store from being
        garbage collected. Recommended for developing.

        See https://github.com/nix-community/nix-direnv#via-home-manager
        */
        keep-outputs = true;
        keep-derivations = true;

        trusted-users = [
          "root"
          "@wheel"
        ];
      };

      # disable nix-channel etc. as I'm using flakes for managing nixpkgs versions
      channel.enable = false;
    };

    nixpkgs = {
      # We use nixpkgs supplied through the flake for less duplication and central configuration.
      pkgs = pkgsFlake;

      /*
      Colmena has some special eval logic for nixpkgs and tries to write some things into
      `nixpkgs.config` and `nixpkgs.overlay`. The problem is that because I'm supplying `nixpkgs.pkgs`
      and using the readOnlyPkgs module (see above), these must not be defined.

      So even though these options are set to the same values by nixosModules.readOnlyPkgs already, we
      force them to override Colmena and prevent evaluation failure due to multiple definitions.
      */
      config = lib.mkForce pkgsFlake.config;
      overlays = lib.mkForce pkgsFlake.overlays;
    };
  };
}
