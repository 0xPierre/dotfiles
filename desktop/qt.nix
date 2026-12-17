# Qt theming, shared by every desktop: Catppuccin Mocha through Kvantum,
# configured with qt6ct.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.desktop;

  kvantumTheme = pkgs.catppuccin-kvantum.override {
    variant = "mocha";
    accent = "mauve";
  };
in
{
  config = lib.mkIf (cfg.gnome.enable || cfg.hyprland.enable) {
    qt = {
      enable = true;

      # The "qtct" preset sets QT_QPA_PLATFORMTHEME=qt5ct, which Qt 6 apps don't pick up
      platformTheme = {
        name = "qt6ct";
        package = [
          pkgs.libsForQt5.qt5ct
          pkgs.qt6Packages.qt6ct
        ];
      };

      # Style is picked in qt6ct, QT_STYLE_OVERRIDE would force it on every app
      style.package = [
        pkgs.libsForQt5.qtstyleplugin-kvantum
        pkgs.qt6Packages.qtstyleplugin-kvantum
      ];

      qt6ctSettings.Appearance = {
        icon_theme = config.gtk.iconTheme.name;
        standard_dialogs = "xdgdesktopportal";
        style = "kvantum";
      };

      kvantum.enable = true;
      kvantum.settings.General.theme = "catppuccin-mocha-mauve";
    };

    xdg.configFile."Kvantum/catppuccin-mocha-mauve".source =
      "${kvantumTheme}/share/Kvantum/catppuccin-mocha-mauve";
  };
}
