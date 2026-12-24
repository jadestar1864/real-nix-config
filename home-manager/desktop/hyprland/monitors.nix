{
  config,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  wayland.windowManager.hyprland.settings.monitor = let
    mkMonitor = display: {
      output = display.port;
      mode = "${toString display.width}x${toString display.height}@${toString display.refreshRate}";
      position = "${toString display.posX}x${toString display.posY}";
      inherit (display) scale;
    };
  in
  with config.jadestar.displays;
  [
    (mkMonitor main)
  ]
  ++ lib.optional (secondary != null) (mkMonitor secondary)
  ++ lib.optional ((builtins.length auxiliary) > 0) (map mkMonitor auxillary);
}
