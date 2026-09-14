# GTK theming, shared by every desktop. Also writes the matching
# org/gnome/desktop/interface dconf keys (color scheme, theme, icons, cursor).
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
  config = lib.mkIf (cfg.gnome.enable || cfg.hyprland.enable) {
    gtk = {
      enable = true;

      colorScheme = "dark";

      gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";

      # libadwaita look for GTK3 apps
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };

      iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };
  };
}
