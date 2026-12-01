{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  services = {
    # Audio
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    
    # Login manager
    greetd = {
      enable = true;
      settings = let
        # - `systemd-cat` connects niri's stdout/stderr to systemd journal
        #   - view niri logs with `journalctl --user -t niri`
        # - `nu --login` runs niri inside a nushell running as login shell
        # - so that env vars and setup in login.nu are used
        # - otherwise greetd only loads `.profile` and `/etc/profile`
        niriRun = ''
          ${config.home-manager.users.jaden.programs.nushell.package}/bin/nu --login --commands "^systemd-cat --identifier=niri ${config.programs.niri.package}/bin/niri-session"
        '';
      in {
        default_session = {
          command = let
            timeFormat = "%Y-%m-%d | %H:%M:%S";
            greeting = "Welcome! Access is restricted.";
          in "${pkgs.tuigreet}/bin/tuigreet --time --time-format '${timeFormat}' --greeting '${greeting}' --cmd '${niriRun}'";
          user = "greeter";
        };
      };
    };
    
    gnome.gnome-keyring.enable = true;
  };
  
  programs = {
    dconf.enable = true;
    niri.enable = true;
    seahorse.enable = true;
    thunar.enable = true; # File explorer
  };
  systemd.user.services.niri.enableDefaultPath = false;
}
