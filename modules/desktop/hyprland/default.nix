{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    # wayland.windowManager.hyprland = {
    #   enable = true;
    #   package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    #   portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    # };
  };
}
