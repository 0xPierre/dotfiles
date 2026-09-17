# Noctalia: bar, control center, notifications, OSD, lock screen, idle, wallpaper,
# session menu, screenshots and polkit agent.
#
# This file is the base config. Changes made in Noctalia's settings window are
# saved on top of it in ~/.config/noctalia/settings.toml.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  p = import ../../../palette.nix;
  brightnessctl = lib.getExe pkgs.brightnessctl;
in
{
  imports = [
    inputs.noctalia.homeModules.default
    ./plugins
  ];

  config = lib.mkIf config.desktop.hyprland.enable {
    programs.noctalia = {
      enable = true;
      systemd.enable = true;

      settings = {
        shell = {
          font_family = p.font;
          time_format = "{:%H:%M}";
          date_format = "%A %d %B";
          telemetry_enabled = false;
          polkit_agent = true;

          panel = {
            transparency_mode = "glass";
            control_center_placement = "attached";
            session_placement = "floating";
          };

          screenshot = {
            directory = "~/Pictures/Screenshots";
            save_to_file = true;
            copy_to_clipboard = true;
          };
        };

        theme = {
          mode = "dark";
          source = "builtin";
          builtin = "Catppuccin";
        };

        # Same image as GNOME (modules/desktop/gnome/home.nix)
        wallpaper = {
          enabled = true;
          fill_mode = "crop";
          default.path = "${p.wallpaper}";
        };

        lockscreen = {
          enabled = true;
          lock_before_suspend = true;
          blur_intensity = 0.6;
          tint_intensity = 0.3;
        };

        idle = {
          behavior_order = [
            "dim"
            "lock"
            "screen-off"
            "suspend"
          ];
          behavior = {
            dim = {
              timeout = 240;
              action = "command";
              command = "${brightnessctl} -s set 10%";
              resume_command = "${brightnessctl} -r";
            };
            lock = {
              timeout = 300;
              action = "lock";
              enabled = true;
            };
            screen-off = {
              timeout = 360;
              action = "screen_off";
              enabled = true;
            };
            suspend = {
              timeout = 900;
              action = "lock_and_suspend";
              enabled = true;
            };
          };
        };

        # Internal panel runs on the NVIDIA GPU (MUX mode)
        brightness.monitor.eDP-1 = {
          backend = "backlight";
          backlight_device = "nvidia_0";
        };

        notification.layer = "overlay";

        bar.main = {
          position = "top";
          thickness = 32;
          # Full-width and flat
          radius = 0;
          margin_ends = 0;
          margin_edge = 0;
          padding = 10;
          shadow = false;
          capsule = false;

          start = [ "workspaces" ];
          center = [ "clock" ];
          # Plugin widgets are "<author>/<plugin>:<widget>" (see ./plugins)
          end = [
            "media"
            "tray"
            "notifications"
            "network"
            "harveywuk/airpods:airpods"
            "bluetooth"
            "volume"
            "brightness"
            "battery"
            "control-center"
            "session"
          ];
        };
      };
    };
  };
}
