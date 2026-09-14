# Notifications and notification center (SUPER + N)
{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.swaync = {
      enable = true;

      settings = {
        positionX = "right";
        positionY = "top";
        layer = "overlay";

        control-center-margin-top = 8;
        control-center-margin-bottom = 8;
        control-center-margin-right = 8;
        control-center-width = 400;
        notification-window-width = 400;
        fit-to-screen = true;

        timeout = 5;
        timeout-low = 3;
        timeout-critical = 0;

        widgets = [
          "title"
          "dnd"
          "mpris"
          "notifications"
        ];
      };
    };
  };
}
