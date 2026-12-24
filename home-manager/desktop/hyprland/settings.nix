{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  wayland.windowManager.hyprland.settings = {
    mod = {
      _var = "SUPER";
    };

    config = {
      input = {
        accel_profile = "flat";
        follow_mouse = 2;
        
        touchpad = {
          natural_scroll = true;
          tap_to_click = true;  
        };
      };

      general = {
        gaps_in = 5;
        gaps_out = 20;
        border_size = 2;
        col = {
          active_border = {
            colors = ["rgba(33ccffee)" "rgba(00ff99ee)"];
            angle = 45;
          };
          inactive_border = "rgba(595959aa)";
        };
        layout = "scrolling";
      };

      decoration = {
        rounding       = 10;
        rounding_power = 2;

        active_opacity   = 1.0;
        inactive_opacity = 1.0;

        shadow = {
          enabled      = true;
          range        = 4;
          render_power = 3;
          color        = lib.mkLuaInline "0xee1a1a1a";
        };

        blur = {
          # Reduce effects to lower power draw on mobile devices
          enabled   = !config.jadestar.mobile;
          size      = 3;
          passes    = 1;
          vibrancy  = 0.1696;
        };
      };

      xwayland = {
        # Mitigate pixelation on xwayland windows
        force_zero_scaling = true;
      };

      misc = {
        disable_hyprland_logo = true;
      };
    };

    env = [
      {_args = ["GDK_SCALE" (toString config.jadestar.displays.main.scale)];}
      {_args = ["XCURSOR_SIZE" "32"];}
    ];

    gesture = [
      {
        fingers = 3;
        direction = "vertical";
        action = "workspace";
      }
    ];

    window_rule = [
      {
        match.class = "zen-beta";
        scrolling_width = 1.0;
      }
      {
        match.class = "bitwarden";
        no_screen_share = true;
      }
      {
        name = "fix-xwayland-drags";
        match = {
          class = "^$";
          title = "^$";
          xwayland = true;
          float = true;
          fullscreen = false;
          pin = false;
        };
        no_focus = true;
      }
    ];

    bind = let
      mkBind = keyExp: dispatcherExp: extraFlags: {
        _args = [
          (lib.generators.mkLuaInline keyExp)
          (lib.generators.mkLuaInline dispatcherExp)
          extraFlags
        ];
      };
      mkCmdBind = keyExp: cmd: extraFlags: mkBind keyExp "hl.dsp.exec_cmd('${cmd}')" extraFlags;

      directions = {
        Left = "left";
        Up = "up";
        Right = "right";
        Down = "down";
        H = "left";
        K = "up";
        L = "right";
        J = "down";
        # Scrolling
        mouse_left = "left";
        mouse_right = "right";
      };

      focusBinds = lib.mapAttrsToList (key: direction: mkBind "mod .. \" + ${key}\"" "hl.dsp.focus({ direction = \"${direction}\" })" {}) directions;
      focusMonitorBinds = lib.mapAttrsToList (key: direction: mkBind "mod .. \" + SHIFT + ${key}\"" "hl.dsp.focus({ monitor = \"${direction}\" })" {}) directions;
      # "moveBinds" would be on this line to generate binds to move windows,
      # but we're using scrolling layout, so we only care about moving columns with hl.dsp.layout and the "swapcol" layout message
      moveToMonitorBinds = lib.mapAttrsToList (key: direction: mkBind "mod .. \" + CTRL + SHIFT + ${key}\"" "hl.dsp.window.move({ monitor = \"${direction}\" })" {}) directions;

      # Using workspace queries to select next or previous workspace on the monitor
      workspaceDirections = {
        # Page Up
        Prior = "r-1";
        # Page Down
        Next = "r+1";
        U = "r-1";
        I = "r+1";
        # Scrolling
        mouse_up = "r-1";
        mouse_down = "r+1";
      };

      focusWorkspaceDirBinds = lib.mapAttrsToList (key: direction: mkBind "mod .. \" + ${key}\"" "hl.dsp.focus({ workspace = \"${direction}\", on_current_monitor = true })" {}) workspaceDirections;
      moveToWorkspaceDirBinds = lib.mapAttrsToList (key: direction: mkBind "mod .. \" + CTRL + ${key}\"" "hl.dsp.window.move({ workspace = \"${direction}\", on_current_monitor = true })" {}) workspaceDirections;

      focusWorkspaceBinds = map (x: mkBind "mod .. \" + ${toString x}\"" "hl.dsp.focus({ workspace = ${toString x} })" {}) (lib.range 1 9);
      moveToWorkspaceBinds = map (x: mkBind "mod .. \" + CTRL + ${toString x}\"" "hl.dsp.window.move({ workspace = ${toString x} })" {}) (lib.range 1 9);
    in builtins.concatLists [
      [
        # Close windows
        (mkBind "mod .. \" + Q\"" "hl.dsp.window.close()" {})
        # foot terminal
        (mkCmdBind "mod .. \" + T\"" "${config.programs.foot.package}/bin/footclient" {})
        # rofi
        (mkCmdBind "mod .. \" + D\"" "pkill rofi || ${config.programs.rofi.package}/bin/rofi -show drun" {})
        # swaylock
        (mkCmdBind "mod .. \" + SHIFT + L\"" "${config.programs.swaylock.package or "/usr"}/bin/swaylock" {})

        # Multimedia keys
        (mkCmdBind "\"XF86AudioRaiseVolume\"" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0" {locked = true; repeating = true;})
        (mkCmdBind "\"XF86AudioLowerVolume\"" "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-" {locked = true; repeating = true;})
        (mkCmdBind "\"XF86AudioMute\"" "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" {locked = true;})
        (mkCmdBind "\"XF86AudioMicMute\"" "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle" {locked = true;})
        (mkCmdBind "\"XF86AudioPlay\"" "playerctl play-pause" {locked = true;})
        (mkCmdBind "\"XF86AudioStop\"" "playerctl stop" {locked = true;})
        (mkCmdBind "\"XF86AudioPrev\"" "playerctl previous" {locked = true;})
        (mkCmdBind "\"XF86AudioNext\"" "playerctl next" {locked = true;})

        (mkCmdBind "\"XF86MonBrightnessUp\"" "brightnessctl --class=backlight set +10%" {locked = true; repeating = true;})
        (mkCmdBind "\"XF86MonBrightnessDown\"" "brightnessctl --class=backlight set 10%-" {locked = true; repeating = true;})

        (mkCmdBind "\"XF86SelectiveScreenshot\"" "${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp)\" -  | ${pkgs.swappy}/bin/swappy -f -" {})
        (mkCmdBind "mod .. \" + XF86SelectiveScreenshot\"" "${pkgs.grim}/bin/grim -g \"$(${pkgs.slurp}/bin/slurp -d)\" -  | ${pkgs.wl-clipboard}/bin/wl-copy" {})

        # Moving windows in and out of columns
        (mkBind "mod .. \" + bracketleft\"" "hl.dsp.layout(\"consume_or_expel prev\")" {})
        (mkBind "mod .. \" + bracketright\"" "hl.dsp.layout(\"consume_or_expel next\")" {})
        (mkBind "mod .. \" + comma\"" "hl.dsp.layout(\"consume\")" {})
        (mkBind "mod .. \" + period\"" "hl.dsp.layout(\"expel\")" {})

        # Modifying column sizes
        (mkBind "mod .. \" + R\"" "hl.dsp.layout(\"colresize +conf\")" {})
        (mkBind "mod .. \" + SHIFT + R\"" "hl.dsp.layout(\"colresize -conf\")" {})
        (mkBind "mod .. \" + CTRL + R\"" "hl.dsp.layout(\"colresize 0.5\")" {})

        # Fullscreen and maximize
        (mkBind "mod .. \" + F\"" "hl.dsp.layout(\"colresize 1.0\")" {})
        (mkBind "mod .. \" + SHIFT + F\"" "hl.dsp.window.fullscreen({ mode = \"fullscreen\", action = \"toggle\" })" {})
        (mkBind "mod .. \" + M\"" "hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\" })" {})
        (mkBind "mod .. \" + CTRL + F\"" "hl.dsp.layout(\"fit expand\")" {})
        (mkBind "mod .. \" + C\"" "hl.dsp.layout(\"center\")" {})
      
        (mkBind "mod .. \" + V\"" "hl.dsp.window.float({ action = \"toggle\" })" {})

        (mkBind "mod .. \" + SHIFT + E\"" "hl.dsp.window.kill()" {})
        (mkBind "\"CTRL + ALT + DELETE\"" "hl.dsp.window.kill()" {})

        # Binds for moving windows with the mouse by holding ALT
        (mkBind "\"ALT + mouse:272\"" "hl.dsp.window.drag()" {mouse = true;})
        (mkBind "\"ALT + mouse:272\"" "hl.dsp.window.float()" {click = true;})
        (mkBind "\"ALT + mouse:273\"" "hl.dsp.window.resize()" {mouse = true;})

        # Instead of configuring move windows 
        (mkBind "mod .. \" + CTRL + Left\"" "hl.dsp.layout(\"swapcol l\")" {})
        (mkBind "mod .. \" + CTRL + Right\"" "hl.dsp.layout(\"swapcol r\")" {})

        # Special workspace for scratch pad
        (mkBind "mod .. \" + S\"" "hl.dsp.workspace.toggle_special(\"scratch\")" {})
        (mkBind "mod .. \" + CTRL + S\"" "hl.dsp.window.move({ workspace = \"special:scratch\" })" {})
      ]
      focusBinds
      focusMonitorBinds
      moveToMonitorBinds
      focusWorkspaceBinds
      moveToWorkspaceBinds
      focusWorkspaceDirBinds
      moveToWorkspaceDirBinds
    ];
  };
}
