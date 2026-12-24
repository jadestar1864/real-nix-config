/*
  These options are shared with home-manager.
  You probably want to pass values of the NixOS configuration to the home-manager configuration in nixos/users.nix.
*/
{
  config,
  lib,
  ...
}: {
  options.jadestar = {
    minimal = lib.mkOption {
      description = "If enabled, only a minimal set of applications is configured.";
      type = lib.types.bool;
      default = false;
    };
    headless = lib.mkOption {
      description = "If enabled, no graphical environment is configured.";
      type = lib.types.bool;
      default = false;
    };
    mobile = lib.mkOption {
      description = "If enabled, host is mobile.";
      type = lib.types.bool;
      default = false;
    };
    gaming = lib.mkOption {
      description = "If enabled, gaming features are configured.";
      type = lib.types.bool;
      default = false;
    };
    displays = let
      displayType = lib.types.submodule {
        options = {
          port = lib.mkOption {
            description = "The port of the display.";
            example = "DP-3";
            default = null;
            type = lib.types.nullOr lib.types.str;
          };
          width = lib.mkOption {
            description = "The display width.";
            type = lib.types.ints.positive;
          };
          height = lib.mkOption {
            description = "The display height.";
            type = lib.types.ints.positive;
          };
          refreshRate = lib.mkOption {
            description = "The display refresh rate in Hz.";
            type = lib.types.ints.positive;
          };
          posX = lib.mkOption {
            description = "The x-position (from the left) of the top-left corner of display in the global coordinate space.";
            type = lib.types.int;
          };
          posY = lib.mkOption {
            description = "The y-position (from the top) of the top-left corner of display in the global coordinate space.";
            type = lib.types.int;
          };
          scale = lib.mkOption {
            description = "The display scaling factor.";
            type = with lib.types; either float str;
            default = "auto";
          };
        };
      };
    in
    lib.mkOption {
      description = "The displays to be configured.";
      default = null;
      type = lib.types.nullOr (
        lib.types.submodule {
          options = {
            main = lib.mkOption {
              description = "The main display. Has the full status bar and most workspaces.";
              type = displayType;
            };
            secondary = lib.mkOption {
              description = "The secondary display, if there is one. Has a reduced status bar and some secondary workspaces.";
              type = lib.types.nullOr displayType;
              default = null;
            };
            auxiliary = lib.mkOption {
              description = "Auxiliary displays, if any. These use a reduced status bar and have no workspaces assigned by default.";
              type = lib.types.listOf displayType;
              default = [ ];
            };
          };
        }
      );
    };

  };

  config = {
    assertions = [
      {
        assertion = config.jadestar.minimal -> config.jadestar.headless;
        message = "A non-headless system cannot be minimal";
      }
      {
        assertion = config.jadestar.headless -> (config.jadestar.displays == null);
        message = "Displays cannot be configured for non-headless systems";
      }
      {
        assertion = !config.jadestar.headless -> (config.jadestar.displays.main != null);
        message = "A non-headless system needs a main display (jadestar.displays.main)";
      }
      {
        assertion = config.jadestar.gaming -> !config.jadestar.headless;
        message = "A headless system cannot have gaming features";
      }
    ];
  };
}
