{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  security.rtkit.enable = true;
  services = {
    # Audio
    pipewire = {
      enable = true;
      audio.enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # Login manager
    greetd = {
      enable = true;
      useTextGreeter = true;
      settings = let
        # - `systemd-cat` connects niri's stdout/stderr to systemd journal
        #   - view niri logs with `journalctl --user -t niri`
        #niriRun = "${pkgs.systemd}/bin/systemd-cat --identifier=niri ${config.programs.niri.package}/bin/niri-session";
        hyprlandRun = "${pkgs.systemd}/bin/systemd-cat --identifier=hyprland ${config.programs.hyprland.package}/bin/start-hyprland";
      in {
        default_session = {
          command = let
            timeFormat = "%Y-%m-%d | %H:%M:%S";
            greeting = "Welcome! Access is restricted.";
          in "${pkgs.tuigreet}/bin/tuigreet --time --time-format '${timeFormat}' --greeting '${greeting}' --cmd '${hyprlandRun}'";
          user = "greeter";
        };
      };
    };
    
    gnome.gnome-keyring.enable = true;
  };

  programs = {
    dconf.enable = true;
    seahorse.enable = true;
    thunar.enable = true; # File explorer
  };

  networking.networkmanager = {
    enable = true;
    wifi.backend = lib.mkIf config.jadestar.useIwd "iwd";
  };

  programs.hyprland.enable = true;
  /*
  programs.niri.enable = true;
  systemd.user.services.niri.enableDefaultPath = false;
  */
}
