{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.desktop;
in
{
  imports = [
    ./gnome/home.nix
    ./hyprland/home.nix
  ];

  options.desktop = {
    gnome.enable = lib.mkEnableOption "GNOME";
    hyprland.enable = lib.mkEnableOption "Hyprland";
  };

  config = lib.mkIf (cfg.gnome.enable || cfg.hyprland.enable) {
    home.pointerCursor = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
      size = 24;
    };
  };
}
