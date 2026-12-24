{
  config,
  lib,
  ...
}:
lib.mkIf (!config.jadestar.headless) {
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    style = ./waybar-style.css;
    settings = {
      mainBar = {
        layer = "bottom";
        position = "bottom";
        mod = "dock";
        exclusive = true;
        gtk-layer-shell = true;
        margin-bottom = -1;
        passthrough = false;
        height = 41;
        modules-left = ["custom/os_button" "hyprland/workspaces" "wlr/taskbar"];
        modules-center = [];
        modules-right = [
          "cpu"
          "temperature"
          "memory"
          "disk"
          "tray"
          "pulseaudio"
          "network"
          "bluetooth"
          "battery"
          "hyprland/language"
          "clock"
        ];

        "custom/os_button" = {
          format = "";
          on-click = "rofi -show drun";
          tooltip = false;
        };
        "hyprland/workspaces" = {
          icon-size = 32;
          spacing = 16;
          on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"r-1\" })'";
          on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"r+1\" })'";
        };
        "wlr/taskbar" = {
          format = "{icon} {title:.17}";
          icon-size = 28;
          spacing = 3;
          on-click-middle = "close";
          tooltip-format = "{title}";
          ignore-list = [];
          on-click = "activate";
        };
        cpu = {
          interval = 5;
          format = " {usage}%";
          max-length = 10;
        };
        temperature = {
          hwmon-path-abs = "/sys/devices/platform/coretemp.0/hwmon";
          input-filename = "temp2_input";
          critical-threshold = 75;
          tooltip = false;
          format-critical = "({temperatureF}°F)";
          format = "({temperatureF}°F)";
        };
        memory = {
          interval = 10;
          format = " {percentage}%";
          max-length = 10;
          tooltip = true;
          tooltip-format = "RAM - {used:0.1f}GiB used";
        };
        disk = {
          interval = 30;
          format = "󰋊 {percentage_used}%";
          path = "/";
          tooltip = true;
          unit = "GB";
          tooltip-format = "Available {free} of {total}";
        };
        tray = {
          icon-size = 18;
          spacing = 3;
        };
        pulseaudio = {
          max-volume = 150;
          scroll-step = 10;
          format = "{icon}";
          tooltip-format = "{volume}%";
          format-muted = " ";
          format-icons = {
            default = [
               " "
               " "
               " "
            ];
          };
          on-click = "pwvucontrol";
        };
        network = {
          format-wifi = " {icon}";
          format-ethernet = "  ";
          format-disconnected = "󰌙";
          format-icons = ["󰤯 " "󰤟 " "󰤢 " "󰤢 " "󰤨 "];
          tooltip = false;
        };
        "bluetooth" = lib.mkIf (config.home.hostName != null) {
          controller = config.home.hostName; # by default the controller alias is the hostname
          format = " {status}";
          format-on = " 0";
          format-connected = " {num_connections}";
          tooltip-format = "{controller_alias} ({controller_address})";
          tooltip-format-connected = ''
            {controller_alias} {status} ({controller_address})

            Connections:
            {device_enumerate}'';
          tooltip-format-enumerate-connected = "{device_alias} ({device_address})";
          on-click = "rofi-bluetooth";
        };
        battery = {
          states = {
            good = 95;
            warning = 30;
            critical = 20;
          };
          format = "{icon} {capacity}%";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-alt = "{time} {icon}";
          format-icons = ["󰂎" "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹"];
        };
        "hyprland/language" = {
          format = "{}";
          format-en = "ENG";
        };
        clock = {
          format = "      {:%R\n %d.%m.%Y}";
          tooltip-format = "<tt><small>{calendar}</small></tt>";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            on-click-right = "mode";
            format = {
              months = "<span color='#ffead3'><b>{}</b></span>";
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              today = "<span color='#ff6699'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-click-forward = "tz_up";
            on-click-backward = "tz_down";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };
      };
    };
  };
}
