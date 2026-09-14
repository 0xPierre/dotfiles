{ config, lib, ... }:

let
  users = lib.attrValues config.home-manager.users;
  enabledByAUser = name: {
    default = lib.any (user: user.desktop.${name}.enable) users;
    defaultText = lib.literalExpression "true if any home-manager user enables desktop.${name}";
  };
  cfg = config.desktop;
in
{
  imports = [
    ./gnome
    ./hyprland
  ];

  options.desktop = {
    gnome.enable = lib.mkEnableOption "GNOME" // enabledByAUser "gnome";
    hyprland.enable = lib.mkEnableOption "Hyprland" // enabledByAUser "hyprland";
  };

  config = {
    home-manager.sharedModules = [ ./home.nix ];

    services.displayManager.gdm.enable = lib.mkIf (cfg.gnome.enable || cfg.hyprland.enable) true;

    # Run Electron/Chromium apps natively on Wayland
    environment.sessionVariables.NIXOS_OZONE_WL = lib.mkIf (
      cfg.gnome.enable || cfg.hyprland.enable
    ) "1";
  };
}
