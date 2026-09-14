{
  config,
  lib,
  ...
}:

let
  # translucent popups that get blurred behind them
  popups = "vicinae|logout_dialog|swaync-control-center|swaync-notification-window";
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    wayland.windowManager.hyprland = {
      # No gaps, borders or rounding when a workspace has a single tiled window (SUPER + S)
      extraLuaFiles.smartgaps = ./smartgaps.lua;

      settings = {
        layer_rule = [
          {
            match.namespace = "^(${popups}|waybar)$";
            blur = true;
          }
          {
            match.namespace = "^(${popups})$";
            ignore_alpha = 0.5;
          }
          {
            match.namespace = "^waybar$";
            ignore_alpha = 0.1;
          }
        ];

        window_rule = [
          {
            match.class = "^(org.gnome.Calculator)$";
            float = true;
            size = "360 490";
          }

          # Picture-in-Picture stays floating on top
          {
            match.title = "^(Picture-in-Picture)$";
            float = true;
            pin = true;
          }

          # throw sharing indicators away
          {
            match.title = "^(Zen — Sharing Indicator|Firefox — Sharing Indicator)$";
            workspace = "special silent";
          }
          {
            match.title = "^(.*is sharing (your screen|a window).)$";
            workspace = "special silent";
          }

          # don't go idle while watching videos
          {
            match.class = "^(mpv|io.github.celluloid_player.Celluloid)$";
            idle_inhibit = "focus";
          }
          {
            match.class = "^(zen|firefox|chromium-browser)$";
            idle_inhibit = "fullscreen";
          }

          # dim around dialogs
          {
            match.class = "^(gcr-prompter|xdg-desktop-portal-gtk|polkit-gnome-authentication-agent-1)$";
            dim_around = true;
          }
        ];
      };
    };
  };
}
