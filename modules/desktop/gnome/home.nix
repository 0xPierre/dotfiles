# Per-user GNOME settings (dconf + shell extensions).
#
# To find a key: run `dconf watch /`, change the setting in the GUI, copy the
# path/value here. `nix run nixpkgs#dconf2nix` converts a whole `dconf dump /`.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  wallpaper = ../../../assets/images/wallpaper.jpg;
in
{
  config = lib.mkIf config.desktop.gnome.enable {
    programs.gnome-shell = {
      enable = true;
      extensions = with pkgs.gnomeExtensions; [
        { package = appindicator; }
        { package = dash-to-dock; }
      ];
    };

    dconf.settings = {
      "org/gnome/shell" = {
        favorite-apps = [
          "zen.desktop"
        ];
      };
      "org/gnome/desktop/background" = {
        picture-uri = "file://${wallpaper}";
        picture-uri-dark = "file://${wallpaper}";
        picture-options = "zoom";
      };

      # color-scheme, cursor and themes are set by modules/desktop/gtk.nix
      "org/gnome/desktop/interface" = {
        monospace-font-name = "JetBrainsMono Nerd Font 11";
      };

      # TEMPORARY: never let GNOME suspend, it hard-kills this machine
      # (see system/services/power.nix for the SMU/ALIB details).
      "org/gnome/settings-daemon/plugins/power" = {
        sleep-inactive-ac-type = "nothing";
        sleep-inactive-battery-type = "nothing";
        power-button-action = "interactive";
      };

      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,maximize,close";
      };

      "org/gnome/mutter" = {
        edge-tiling = true;
        dynamic-workspaces = true;
      };

      "org/gnome/shell/extensions/dash-to-dock" = {
        dock-position = "BOTTOM";
        intellihide = true;
        dock-fixed = false;
        dash-max-icon-size = 48;
        extend-height = false;
        show-trash = false;
        click-action = "focus-minimize-or-previews";
        show-mounts = false;
      };
      "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal" = {
        name = "Terminal";
        command = "kgx";
        binding = "<Super>Return";
      };
      "org/gnome/settings-daemon/plugins/media-keys" = {
        custom-keybindings = [
          "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/terminal/"
        ];
      };
    };
  };
}
