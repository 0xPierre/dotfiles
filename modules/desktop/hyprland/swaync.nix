{
  config,
  lib,
  ...
}:

let
  p = import ./palette.nix;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.swaync = {
      enable = true;

      settings = {
        positionX = "right";
        positionY = "top";
        layer = "overlay";
        control-center-layer = "top";
        layer-shell = true;
        cssPriority = "user";

        control-center-margin-top = 8;
        control-center-margin-right = 8;
        control-center-margin-bottom = 8;
        control-center-width = 400;
        notification-window-width = 380;

        timeout = 6;
        timeout-low = 3;
        timeout-critical = 0;
        fit-to-screen = true;
        hide-on-clear = true;
        hide-on-action = true;
        image-visibility = "when-available";

        widgets = [
          "title"
          "dnd"
          "mpris"
          "notifications"
        ];
        widget-config = {
          title = {
            text = "Notifications";
            clear-all-button = true;
            button-text = "Clear";
          };
          dnd.text = "Do not disturb";
          mpris = {
            image-size = 64;
            blur = true;
          };
        };
      };

      style = ''
        * {
          font-family: "${p.font}";
          font-size: 13px;
        }

        .notification-row {
          outline: none;
          background: transparent;
        }

        .notification {
          margin: 6px;
          padding: 0;
          border-radius: 12px;
          border: 1px solid alpha(#${p.accent}, 0.1);
          background: alpha(#${p.base}, 0.8);
          color: #${p.text};
          box-shadow: none;
        }

        .notification-content {
          padding: 10px;
        }

        .notification.critical {
          border-color: alpha(#${p.urgent}, 0.6);
        }

        .summary {
          font-weight: bold;
          color: #${p.text};
        }

        .body,
        .time {
          color: #${p.subtext};
        }

        .close-button {
          background: alpha(#${p.overlay}, 0.9);
          color: #${p.text};
          border-radius: 100%;
          margin: 6px;
        }

        .notification-default-action:hover,
        .notification-action:hover {
          background: alpha(#${p.accent}, 0.08);
        }

        .control-center {
          border-radius: 14px;
          border: 1px solid alpha(#${p.accent}, 0.1);
          background: alpha(#${p.base}, 0.8);
          color: #${p.text};
        }

        .widget-title,
        .widget-dnd,
        .widget-mpris {
          margin: 8px 12px;
        }

        .widget-title > button {
          border-radius: 8px;
          border: none;
          background: alpha(#${p.overlay}, 0.9);
          color: #${p.text};
          box-shadow: none;
        }

        .widget-title > button:hover {
          background: alpha(#${p.accent}, 0.15);
        }

        .widget-dnd > switch {
          border-radius: 10px;
          background: alpha(#${p.overlay}, 0.9);
        }

        .widget-dnd > switch:checked {
          background: alpha(#${p.accent}, 0.5);
        }

        .widget-dnd > switch slider {
          border-radius: 8px;
          background: #${p.text};
        }

        .blank-window {
          background: transparent;
        }
      '';
    };
  };
}
