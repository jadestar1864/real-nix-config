{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  systemd.user.services.niri-swaybg = {
    Unit = {
      Description = "swaybg wallpaper for Niri";
      PartOf = "graphical-session.target";
      After = "graphical-session.target";
      Requisite = "graphical-session.target";
      ConditionPathExists = "${config.xdg.userDirs.pictures}/wallpaper";
    };
    Service = {
      ExecStart = ["${pkgs.swaybg}/bin/swaybg -m fill -i \"${config.xdg.userDirs.pictures}/wallpaper\""];
      Restart = "on-failure";
    };

    Install = {
      WantedBy = ["graphical-session.target"];
    };
  };
}
