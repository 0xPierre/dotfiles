{
  config,
  lib,
  ...
}:

let
  swaync-client = lib.getExe' config.services.swaync.package "swaync-client";
  settings-app = page: "XDG_CURRENT_DESKTOP=gnome gnome-control-center ${page}";
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings.bar = {
        layer = "top";
        position = "top";
        height = 32;
        margin-top = 8;
        margin-left = 8;
        margin-right = 8;
        spacing = 4;

        modules-left = [
          "ext/workspaces"
          "hyprland/window"
        ];
        modules-center = [ "clock" ];
        modules-right = [
          "mpris"
          "tray"
          "wireplumber"
          "backlight"
          "bluetooth"
          "network"
          "power-profiles-daemon"
          "battery"
          "custom/notifications"
          "custom/power"
        ];

        # Uses the ext-workspace protocol: Hyprland's IPC dispatch (hyprland/workspaces) expects Lua now
        "ext/workspaces" = {
          format = "{name}";
          on-click = "activate";
        };

        "hyprland/window" = {
          max-length = 60;
          separate-outputs = true;
        };

        clock = {
          format = "{:%a %d %b  %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
        };

        mpris = {
          format = "{status_icon} {dynamic}";
          dynamic-len = 40;
          status-icons = {
            playing = "󰐊";
            paused = "󰏤";
          };
        };

        tray.spacing = 8;

        wireplumber = {
          format = "{icon} {volume}%";
          format-muted = "󰖁";
          format-icons = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
          scroll-step = 5;
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = settings-app "sound";
        };

        # `bright` comes from system/services/backlight.nix
        backlight = {
          format = "{icon} {percent}%";
          format-icons = [
            "󰃞"
            "󰃟"
            "󰃠"
          ];
          on-scroll-up = "bright -q -A 5";
          on-scroll-down = "bright -q -U 5";
        };

        bluetooth = {
          format = "󰂯";
          format-disabled = "󰂲";
          format-off = "󰂲";
          format-connected = "󰂱 {num_connections}";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}";
          on-click = settings-app "bluetooth";
        };

        network = {
          format-wifi = "{icon}";
          format-ethernet = "󰈀";
          format-disconnected = "󰤮";
          format-icons = [
            "󰤟"
            "󰤢"
            "󰤥"
            "󰤨"
          ];
          tooltip-format-wifi = "{essid} ({signalStrength}%)";
          tooltip-format-ethernet = "{ifname}";
          on-click = settings-app "wifi";
        };

        power-profiles-daemon = {
          format = "{icon}";
          format-icons = {
            default = "󰾅";
            performance = "󰓅";
            balanced = "󰾅";
            power-saver = "󰾆";
          };
        };

        battery = {
          states = {
            warning = 25;
            critical = 10;
          };
          format = "{icon} {capacity}%";
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰚥 {capacity}%";
          format-icons = [
            "󰁺"
            "󰁻"
            "󰁼"
            "󰁽"
            "󰁾"
            "󰁿"
            "󰂀"
            "󰂁"
            "󰂂"
            "󰁹"
          ];
        };

        "custom/notifications" = {
          format = "{icon}";
          format-icons = {
            none = "󰂜";
            notification = "󰅸";
            dnd-none = "󰪑";
            dnd-notification = "󰪑";
            inhibited-none = "󰂜";
            inhibited-notification = "󰅸";
            dnd-inhibited-none = "󰪑";
            dnd-inhibited-notification = "󰪑";
          };
          return-type = "json";
          exec = "${swaync-client} -swb";
          on-click = "${swaync-client} -t -sw";
          on-click-right = "${swaync-client} -d -sw";
          escape = true;
          tooltip = false;
        };

        "custom/power" = {
          format = "󰐥";
          tooltip = false;
          on-click = "pkill wlogout || ${lib.getExe config.programs.wlogout.package} -p layer-shell";
        };
      };

      style = ''
        * {
          font-family: "JetBrainsMono Nerd Font";
          font-size: 13px;
          min-height: 0;
        }

        window#waybar {
          background: rgba(30, 33, 39, 0.6);
          border-radius: 10px;
          color: #abb2bf;
        }

        tooltip {
          background: rgba(30, 33, 39, 0.9);
          border-radius: 10px;
        }

        #workspaces button {
          padding: 0 8px;
          border-radius: 8px;
          color: #abb2bf;
        }

        #workspaces button.active {
          background: rgba(255, 255, 255, 0.15);
          color: #ffffff;
        }

        #workspaces button.urgent {
          color: #e06c75;
        }

        #workspaces,
        #window,
        #clock,
        #mpris,
        #tray,
        #wireplumber,
        #backlight,
        #bluetooth,
        #network,
        #power-profiles-daemon,
        #battery,
        #custom-notifications,
        #custom-power {
          padding: 0 8px;
          margin: 4px 0;
        }

        #custom-power {
          margin-right: 4px;
        }

        #wireplumber.muted,
        #network.disconnected,
        #bluetooth.disabled,
        #bluetooth.off {
          color: #5c6370;
        }

        #battery.charging,
        #battery.plugged {
          color: #98c379;
        }

        #battery.warning:not(.charging) {
          color: #d19a66;
        }

        #battery.critical:not(.charging) {
          color: #e06c75;
        }
      '';
    };
  };
}
