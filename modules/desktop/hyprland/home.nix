{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
in
{
  imports = [
    ./binds.nix
    ./rules.nix
    ./settings.nix

    ./gammastep.nix
    ./hypridle.nix
    ./hyprlock.nix
    ./hyprpaper.nix
    ./polkit-agent.nix
    ./swaync.nix
    ./tailray.nix
    ./waybar.nix
    ./wlogout.nix
  ];

  config = lib.mkIf config.desktop.hyprland.enable {
    # Start Wayland services (bar, notifications, idle, ...) with Hyprland only, not in GNOME
    wayland.systemd.target = "hyprland-session.target";
    programs.vicinae.systemd.target = "hyprland-session.target";

    # Tie tray.target to the graphical session so tray apps start after it and stop with it
    systemd.user.targets.tray.Unit = {
      Requires = lib.mkForce [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };

    home.packages = with pkgs; [
      grim
      slurp
      wl-clipboard
      inputs.hyprland-contrib.packages.${pkgs.stdenv.hostPlatform.system}.grimblast
      playerctl
    ];

    # Media keys control the last active player
    services.playerctld.enable = true;

    # Monitor Layouts
    services.kanshi = {
      enable = true;
      systemdTarget = "hyprland-session.target";
      settings = [
        {
          profile.name = "laptop";
          profile.outputs = [
            {
              criteria = "eDP-2";
              scale = 1.6;
            }
          ];
        }
        {
          profile.name = "home";
          profile.outputs = [
            {
              criteria = "Samsung Electric Company C34H89x H1AK500000";
              mode = "3440x1440@99.98Hz";
              position = "0,0";
            }
            {
              criteria = "eDP-2";
              scale = 1.6;
              position = "3440,540";
            }
            {
              criteria = "Samsung Electric Company C24F390 H4ZKA06115";
              mode = "1920x1080@60Hz";
              position = "5040,360";
            }
          ];
        }
      ];
    };

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      # General settings, binds and rules live in ./settings.nix, ./binds.nix and ./rules.nix
      settings = {
        # A config reload resets monitor positions, so hand them back to kanshi.
        on = {
          _args = [
            "config.reloaded"
            (lua ''
              function()
                hl.exec_cmd("kanshictl reload")
              end
            '')
          ];
        };
      };
    };
  };
}
