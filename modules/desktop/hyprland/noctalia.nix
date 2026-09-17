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
  p = import ../../palette.nix;
  brightnessctl = lib.getExe pkgs.brightnessctl;

  # Patched librepods fork required by the harveywuk/airpods plugin
  # (status file + `status`, `ca:`, `onebud:`, `adaptive:` verbs).
  librepods = pkgs.librepods.overrideAttrs (old: {
    version = "0-unstable-2026-09-17";
    src = pkgs.fetchFromGitHub {
      owner = "harveywuk";
      repo = "librepods";
      rev = "4ed49df0b301ac3e6fba9c81dfbbb6726cc52201";
      hash = "sha256-Ygoqz5lnGMwZkys+Q4c4pyAUI0llvpGZ/ij5E91CkAg=";
    };
    sourceRoot = null;
    cmakeFlags = [ "-DBUILD_TESTING=OFF" ];
    buildInputs = old.buildInputs ++ [ pkgs.qt6.qtdeclarative ];
  });
in
{
  imports = [ inputs.noctalia.homeModules.default ];

  config = lib.mkIf config.desktop.hyprland.enable {
    # librepods-ctl on PATH for the AirPods plugin
    home.packages = [ librepods ];

    # AirPods daemon, adapted from the fork's librepods.service
    systemd.user.services.librepods = {
      Unit = {
        Description = "librepods AirPods daemon";
        PartOf = [ config.wayland.systemd.target ];
        After = [ config.wayland.systemd.target ];
      };
      Service = {
        Environment = "QT_LOGGING_RULES=openpods.debug=false";
        ExecStart = "${lib.getExe librepods} --headless";
        Restart = "on-failure";
        RestartSec = 5;
        UMask = "0077";
        StateDirectory = "librepods";
        StateDirectoryMode = "0700";
        ConfigurationDirectory = "AirPodsTrayApp";
        ConfigurationDirectoryMode = "0700";
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = "%t";
        PrivateTmp = true;
        NoNewPrivileges = true;
        RestrictAddressFamilies = "AF_UNIX AF_BLUETOOTH AF_NETLINK";
      };
      Install.WantedBy = [ config.wayland.systemd.target ];
    };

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

        # Community plugins, fetched by Noctalia from its built-in sources
        plugins.enabled = [ "harveywuk/airpods" ];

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
