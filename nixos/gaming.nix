{
  config,
  lib,
  ...
}:
lib.mkIf config.jadestar.gaming {
  programs.steam = {
    enable = true;  
    # Run gamescope in new session from display manager since niri doesn't support HDR
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;
}
