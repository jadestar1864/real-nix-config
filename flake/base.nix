# Base flake module for general config.
{
  inputs,
  config,
  lib,
  pkgsBySystem,
  ...
}: {
  systems = import inputs.systems;

  # Expose some flake-parts debug info. Used for autocomplete by nixd.
  debug = true;

  flake.overlays = {
    /*
    - I use Lix
    - to ensure consistent use of Lix rather than Nix, set up an overlay
    - see: https://lix.systems/add-to-config/#advanced-change
    - note that this should use the same lix package set used in /nixos/nix.nix (i.e. stable)
    */
    lix = (
      final: prev: let
        lixPackageSet = prev.lixPackageSets.stable;
      in {
        inherit (lixPackageSet) nixpkgs-review nix-eval-jobs nix-fast-build;
        # using the colmena overlay from nixpkgs gives an infinite recursion for some reason
        colmena = prev.colmena.override {
          nix = lixPackageSet.lix;
          inherit (lixPackageSet) nix-eval-jobs;
        };
      }
    );

    /*
    This nixpkgs overlay includes the nixpkgs variants I use beside the main stable nixpkgs as
    `pkgs.<variant>` in `pkgs`, so they can be accessed directly through the same `pkgs` value.
    */
    unstable = (
      final: prev: {
        unstable = import inputs.nixpkgs-unstable {
          localSystem = prev.stdenv.hostPlatform.system;
          config = prev.config;
          overlays = [inputs.self.overlays.lix];
        };
        small = import inputs.nixpkgs-small {
          localSystem = prev.stdenv.hostPlatform.system;
          config = prev.config;
          overlays = [inputs.self.overlays.lix];
        };
      }
    );
  };

  /*
  A central set of nixpkgs instances for all systems. It's made available as flake-parts module
  argument and intended to be used everywhere where nixpkgs is needed, so less duplicated instances
  have to be created and there's only one central nixpkgs config.

  This is also useful for Colmena, which needs nixpkgs instances for hosts with the corresponding
  systems.

  Note that this is a top-level flake-parts module argument, not a `perSystem` argument, because
  it's not created per system, instead it has all systems at once.
  */
  _module.args.pkgsBySystem = lib.attrsets.genAttrs config.systems (
    system:
      import inputs.nixpkgs {
        /*
        If `crossSystem` isn't set, `localSystem` simply sets the system that nixpkgs is built on and
        for.

        Using these options is preferred over setting `system` or `platform`.

        See: https://nixos.org/manual/nixpkgs/stable/#sec-cross-usage
        */
        localSystem = system;

        overlays = [
          # adds unstable packages as pkgs.unstable into main pkgs argument
          inputs.self.overlays.unstable

          # overrides Nix with Lix in some packages
          inputs.self.overlays.lix
        ];
        config = {
          allowUnfreePredicate = pkg:
            builtins.elem (lib.getName pkg) [
              "discord"
              "discord-unwrapped"

              "steam"
              "steam-unwrapped"
            ];
        };
      }
  );

  perSystem = {
    system,
    pkgs,
    ...
  }: {
    _module.args = {
      # use the central nixpkgs instances set for `pkgs` in `perSystem`
      pkgs = pkgsBySystem.${system};
    };

    formatter = pkgs.nixfmt-tree;
  };
}
