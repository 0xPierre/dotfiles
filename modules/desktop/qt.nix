# Qt theming, shared by every desktop: libadwaita look through Kvantum,
# configured with qt6ct.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.desktop;

  KvLibadwaita = pkgs.fetchFromGitHub {
    owner = "GabePoel";
    repo = "KvLibadwaita";
    rev = "1f4e0bec44b13dabfa1fe4047aa8eeaccf2f3557";
    hash = "sha256-32RlnRBNJajD0Ps+vZSwVfDj6HzPpZjfm/LBG7u0eDg=";
    sparseCheckout = [ "src" ];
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
      kvantum.settings.General.theme = "KvLibadwaitaDark";
    };

    xdg.configFile."Kvantum" = {
      source = "${KvLibadwaita}/src";
      recursive = true;
    };
  };
}
