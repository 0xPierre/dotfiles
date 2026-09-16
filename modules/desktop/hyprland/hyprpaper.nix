{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  p = import ./palette.nix;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.hyprpaper = {
      enable = true;
      package = inputs.hyprpaper.packages.${pkgs.stdenv.hostPlatform.system}.default;

      settings = {
        splash = false;
        ipc = false;

        # Same image as GNOME (modules/desktop/gnome/home.nix)
        wallpaper = [
          {
            monitor = "";
            path = "${p.wallpaper}";
            fit_mode = "cover";
          }
        ];
      };
    };
  };
}
