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
            # TEMPORARY(Not so temporary for the moment): disabled, suspend hard-kills this machine. s2idle wedges
            # the SMU (AZAL._PS3 -> ALIB -> AE_AML_LOOP_TIMEOUT, then amd_pmc
            # "suspend failed: -110"), see system/services/power.nix.
            # Re-enable once a suspend survives on this firmware.
            suspend = {
              timeout = 900;
              action = "lock_and_suspend";
              enabled = false;
            };
          };
        };

        # In hybrid MUX mode the panel hangs off the iGPU, so the backlight device
        # is amdgpu's, not nvidia_0. Left to Noctalia's own detection.
        brightness.monitor.eDP-1.backend = "backlight";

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

    # Same three captures as the Print binds (../binds.nix), reachable from the
    # app launcher. The short sleep lets the launcher window disappear first,
    # otherwise it ends up in the frame Noctalia freezes.
    xdg.desktopEntries =
      let
        shot =
          mode:
          pkgs.writeShellScript "noctalia-screenshot-${mode}" ''
            sleep 0.4
            exec ${lib.getExe config.programs.noctalia.package} msg screenshot-${mode}
          '';
        entry = mode: title: {
          name = title;
          genericName = "Screenshot";
          comment = "Saved to ~/Pictures/Screenshots and copied to the clipboard";
          exec = "${shot mode}";
          icon = "camera-photo-symbolic";
          terminal = false;
          startupNotify = false;
          categories = [
            "Utility"
            "Graphics"
          ];
          settings.Keywords = "screenshot;capture;screen;grab;snip;";
        };
      in
      {
        noctalia-screenshot-region = entry "region" "Screenshot Region";
        noctalia-screenshot-fullscreen = entry "fullscreen" "Screenshot Full Screen";
        noctalia-screenshot-annotate = entry "annotate" "Screenshot Annotate";
      };
  };
}
