{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  lock = "loginctl lock-session";
  dpms = action: "hyprctl dispatch 'hl.dsp.dpms({ action = \"${action}\" })'";

  # seconds of inactivity before the screen turns off
  timeout = 300;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.hypridle = {
      enable = true;

      package = inputs.hypridle.packages.${pkgs.stdenv.hostPlatform.system}.hypridle;

      settings = {
        general = {
          before_sleep_cmd = lock;
          after_sleep_cmd = dpms "enable";
          lock_cmd = "pgrep hyprlock || ${lib.getExe config.programs.hyprlock.package}";
        };

        listener = [
          # dim the screen, `idle-brightness` comes from system/services/backlight.nix
          {
            timeout = timeout - 10;
            on-timeout = "idle-brightness low";
            on-resume = "idle-brightness high";
          }
          {
            inherit timeout;
            on-timeout = dpms "disable";
            on-resume = dpms "enable";
          }
          {
            timeout = timeout + 10;
            on-timeout = lock;
          }
        ];
      };
    };
  };
}
