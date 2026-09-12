{ lib, ... }:

{
  imports = [
    ./gnome/home.nix
  ];

  options.desktop = {
    gnome.enable = lib.mkEnableOption "GNOME";
    hyprland.enable = lib.mkEnableOption "Hyprland";
  };
}
