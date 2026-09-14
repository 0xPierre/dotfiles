{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.hyprpaper = {
      enable = true;

      package = inputs.hyprpaper.packages.${pkgs.stdenv.hostPlatform.system}.default;

      importantPrefixes = [ "monitor" ];

      settings = {
        splash = false;

        wallpaper = [
          {
            monitor = "";
            path = config.theme.wallpaper;
            fit_mode = "cover";
          }
        ];
      };
    };
  };
}
