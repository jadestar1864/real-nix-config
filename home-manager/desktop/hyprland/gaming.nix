{
  config,
  lib,
  ...
}:
lib.mkIf config.jadestar.gaming {
  wayland.windowManager.hyprland.settings = {
    # 
    workspace_rule = [
      {
        workspace = 10;
        no_rounding = true;
        no_border = true;
      }
    ];

    window_rule = [
      {
        match = {
          class = "steam";
          initial_title = "Friends List";
        };
        float = true;
      }
      {
        match.class = "gamescope";
        fullscreen = true;
        workspace = 10;
        monitor = config.jadestar.displays.main.port;
      }
    ];

    bind = [
      {
        _args = [
          (lib.mkLuaInline "mod .. \" + 0\"")
          (lib.mkLuaInline "hl.dsp.focus({ workspace = 10 })")
          {}
        ];
      }
      {
        _args = [
          (lib.mkLuaInline "mod .. \" + CTRL + 0\"")
          (lib.mkLuaInline "hl.dsp.window.move({ workspace = 10 })")
          {}
        ];
      }
    ];
  };
}
