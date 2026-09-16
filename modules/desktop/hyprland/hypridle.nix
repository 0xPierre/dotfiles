{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;

  # systemd user services don't get the profile PATH, so use absolute paths
  hyprctl = "${inputs.hyprland.packages.${system}.hyprland}/bin/hyprctl";
  hyprlock = lib.getExe config.programs.hyprlock.package;
  brightnessctl = lib.getExe pkgs.brightnessctl;
  loginctl = "${pkgs.systemd}/bin/loginctl";
  systemctl = "${pkgs.systemd}/bin/systemctl";

  dpms = state: "${hyprctl} dispatch 'hl.dsp.dpms({ action = \"${state}\" })'";
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.hypridle = {
      enable = true;
      package = inputs.hypridle.packages.${system}.hypridle;

      settings = {
        general = {
          lock_cmd = "${pkgs.procps}/bin/pidof hyprlock || ${hyprlock}";
          # Lid close and manual suspend lock first
          before_sleep_cmd = "${loginctl} lock-session";
          after_sleep_cmd = dpms "on";
        };

        listener = [
          # 4 min: dim
          {
            timeout = 240;
            on-timeout = "${brightnessctl} -s set 10%";
            on-resume = "${brightnessctl} -r";
          }
          # 5 min: lock
          {
            timeout = 300;
            on-timeout = "${loginctl} lock-session";
          }
          # 6 min: screen off
          {
            timeout = 360;
            on-timeout = dpms "off";
            on-resume = "${dpms "on"} && ${brightnessctl} -r";
          }
          # 15 min: suspend
          {
            timeout = 900;
            on-timeout = "${systemctl} suspend";
          }
        ];
      };
    };
  };
}
