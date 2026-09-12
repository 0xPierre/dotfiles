{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.gnome.enable {
    services.desktopManager.gnome.enable = true;

    environment.gnome.excludePackages = with pkgs; [
      gnome-tour
    ];
  };
}
