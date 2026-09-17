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
  p = import ../palette.nix;

  # libadwaita / adw-gtk3 named colors, recolored to Catppuccin Mocha
  css = ''
    @define-color accent_color #${p.accent};
    @define-color accent_bg_color #${p.accent};
    @define-color accent_fg_color #${p.crust};
    @define-color destructive_color #${p.red};
    @define-color destructive_bg_color #${p.red};
    @define-color destructive_fg_color #${p.crust};
    @define-color success_color #${p.green};
    @define-color success_bg_color #${p.green};
    @define-color success_fg_color #${p.crust};
    @define-color warning_color #${p.yellow};
    @define-color warning_bg_color #${p.yellow};
    @define-color warning_fg_color #${p.crust};
    @define-color error_color #${p.red};
    @define-color error_bg_color #${p.red};
    @define-color error_fg_color #${p.crust};
    @define-color window_bg_color #${p.base};
    @define-color window_fg_color #${p.text};
    @define-color view_bg_color #${p.base};
    @define-color view_fg_color #${p.text};
    @define-color headerbar_bg_color #${p.mantle};
    @define-color headerbar_fg_color #${p.text};
    @define-color headerbar_backdrop_color #${p.base};
    @define-color headerbar_shade_color rgba(0, 0, 0, 0.36);
    @define-color sidebar_bg_color #${p.mantle};
    @define-color sidebar_fg_color #${p.text};
    @define-color sidebar_backdrop_color #${p.mantle};
    @define-color secondary_sidebar_bg_color #${p.crust};
    @define-color secondary_sidebar_fg_color #${p.text};
    @define-color card_bg_color #${p.surface0};
    @define-color card_fg_color #${p.text};
    @define-color dialog_bg_color #${p.mantle};
    @define-color dialog_fg_color #${p.text};
    @define-color popover_bg_color #${p.mantle};
    @define-color popover_fg_color #${p.text};
    @define-color thumbnail_bg_color #${p.surface0};
    @define-color thumbnail_fg_color #${p.text};
  '';
in
{
  config = lib.mkIf (cfg.gnome.enable || cfg.hyprland.enable) {
    gtk = {
      enable = true;

      colorScheme = "dark";

      gtk2.configLocation = "${config.xdg.configHome}/gtk-2.0/gtkrc";

      # libadwaita look for GTK3 apps, recolored below
      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };

      gtk3.extraCss = css;
      gtk4.extraCss = css;

      iconTheme = {
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
      };
    };
  };
}
