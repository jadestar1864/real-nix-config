{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.jadestar.gaming {
  programs.steam = {
    enable = true;  
    # Run gamescope in new session from display manager since niri doesn't support HDR
    gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;

  # Putting steam-gamescope on tty2
  environment.etc."greetd/tty2.toml".text = ''
    [terminal]
    vt = 2

    [default_session]
    command = "${pkgs.tuigreet}/bin/tuigreet --cmd steam-gamescope"
    user = "greeter"
  '';
  # Copied from greetd module
  systemd.services.greetd-tty2 = {
    description = "greetd on tty2";
    # Don't kill a user session when using nixos-rebuild
    restartIfChanged = false;

    wantedBy = [ "graphical.target" ];
    after = [
      "systemd-user-sessions.service"
      "getty@tty2.service"
      "plymouth-quit-wait.service"
    ];
    wants = [ "systemd-user-sessions.service" ];
    conflicts = [ "getty@tty2.service" ];

    serviceConfig = {
      ExecStart = "${pkgs.greetd}/bin/greetd --config /etc/greetd/tty2.toml";
      Type = "idle";
      Restart = "on-success";
      TimeoutStopSec = 30;
      StandardInput = "tty";
      StandardOutput = "tty";
      StandardError = "journal";
      TTYPath = "/dev/tty2";
      TTYReset = true;
      TTYVHangup = true;
      TTYVTDisallocate = true;
      SendSIGHUP = true;
    };
  };
}
