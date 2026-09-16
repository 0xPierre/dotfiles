{
  config,
  lib,
  pkgs,
  ...
}:

let
  p = import ./palette.nix;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    home.packages = [ pkgs.blueman ];

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings.main = {
        layer = "top";
        position = "top";
        height = 32;
        spacing = 0;

        modules-left = [ "hyprland/workspaces" ];
        modules-center = [ "clock" ];
        modules-right = [
          "tray"
          "network"
          "bluetooth"
          "pulseaudio"
          "backlight"
          "battery"
          "custom/notifications"
          "custom/power"
        ];

        "hyprland/workspaces" = {
          format = "{icon}";
          format-icons = {
            default = "";
            active = "";
            special = "";
          };
          persistent-workspaces."*" = 5;
          on-scroll-up = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e-1\" })'";
          on-scroll-down = "hyprctl dispatch 'hl.dsp.focus({ workspace = \"e+1\" })'";
        };

        clock = {
          format = "{:%a %d %b  %H:%M}";
          tooltip-format = "<tt>{calendar}</tt>";
          calendar = {
            mode = "month";
            weeks-pos = "left";
            format.today = "<b><u>{}</u></b>";
          };
        };

        tray = {
          icon-size = 16;
          spacing = 10;
        };

        network = {
          format-wifi = "{icon}";
          format-ethernet = "󰈀";
          format-disconnected = "󰤮";
          format-icons = [
            "󰤯"
            "󰤟"
            "󰤢"
            "󰤥"
            "󰤨"
          ];
          tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}";
          tooltip-format-ethernet = "{ifname}\n{ipaddr}";
          on-click = "kitty -e nmtui";
        };

        bluetooth = {
          format = "󰂯";
          format-off = "󰂲";
          format-disabled = "󰂲";
          format-connected = "󰂱";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}";
          on-click = "blueman-manager";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰝟";
          format-icons.default = [
            "󰕿"
            "󰖀"
            "󰕾"
          ];
          scroll-step = 5;
          on-click = "pavucontrol";
          on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };

        backlight = {
          format = "{icon} {percent}%";
          format-icons = [
            "󰃞"
            "󰃟"
            "󰃠"
          ];
          on-scroll-up = "brightnessctl -e4 -n2 set 5%+";
          on-scroll-down = "brightnessctl -e4 -n2 set 5%-";
        };

        battery = {
          interval = 30;
          states = {
            warning = 25;
            critical = 10;
          };
          format = "{icon} {capacity}%";
          format-charging = "󰂄 {capacity}%";
          format-plugged = "󰚥 {capacity}%";
          format-icons = [
            "󰁺"
            "󰁼"
            "󰁾"
            "󰂀"
            "󰁹"
          ];
          tooltip-format = "{timeTo}";
        };

        "custom/notifications" = {
          exec = "swaync-client -swb";
          return-type = "json";
          format = "{icon}";
          format-icons = {
            notification = "󰂚";
            none = "󰂜";
            dnd-notification = "󰂛";
            dnd-none = "󰂛";
            inhibited-notification = "󰂚";
            inhibited-none = "󰂜";
            dnd-inhibited-notification = "󰂛";
            dnd-inhibited-none = "󰂛";
          };
          tooltip = false;
          on-click = "swaync-client -t -sw";
          on-click-right = "swaync-client -d -sw";
        };

        "custom/power" = {
          format = "⏻";
          tooltip = false;
          on-click = "pkill wlogout || wlogout -p layer-shell";
        };
      };

      style = ''
        * {
          font-family: "${p.font}";
          font-size: 13px;
          min-height: 0;
          border: none;
          border-radius: 0;
        }

        window#waybar {
          background: alpha(#${p.base}, 0.75);
          color: #${p.text};
          border-bottom: 1px solid alpha(#${p.accent}, 0.08);
        }

        tooltip {
          background: alpha(#${p.surface}, 0.95);
          border: 1px solid alpha(#${p.accent}, 0.15);
          border-radius: 8px;
        }

        #workspaces {
          padding: 0 6px;
        }

        #workspaces button {
          padding: 0 6px;
          color: #${p.muted};
          background: transparent;
        }

        #workspaces button.active {
          color: #${p.text};
        }

        #workspaces button.urgent {
          color: #${p.urgent};
        }

        #workspaces button:hover {
          background: alpha(#${p.accent}, 0.08);
          box-shadow: none;
        }

        #clock {
          font-weight: bold;
        }

        #tray,
        #network,
        #bluetooth,
        #pulseaudio,
        #backlight,
        #battery,
        #custom-notifications,
        #custom-power {
          padding: 0 10px;
          color: #${p.subtext};
        }

        #network:hover,
        #bluetooth:hover,
        #pulseaudio:hover,
        #backlight:hover,
        #battery:hover,
        #custom-notifications:hover,
        #custom-power:hover {
          background: alpha(#${p.accent}, 0.08);
          color: #${p.text};
        }

        #pulseaudio.muted,
        #network.disconnected,
        #bluetooth.off,
        #bluetooth.disabled {
          color: #${p.muted};
        }

        #battery.charging,
        #battery.plugged {
          color: #${p.text};
        }

        #battery.warning:not(.charging) {
          color: #${p.warning};
        }

        #battery.critical:not(.charging) {
          color: #${p.urgent};
        }

        #custom-power {
          padding-right: 14px;
        }
      '';
    };
  };
}
