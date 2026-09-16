{
  config,
  lib,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    # Start Wayland services with Hyprland only, not in GNOME
    wayland.systemd.target = "hyprland-session.target";
    programs.vicinae.systemd.target = "hyprland-session.target";

    # Monitor Layouts
    services.kanshi = {
      enable = true;
      systemdTarget = "hyprland-session.target";
      settings = [
        {
          profile.name = "laptop";
          profile.outputs = [
            {
              criteria = "eDP-2";
              scale = 1.6;
            }
          ];
        }
        {
          profile.name = "home";
          profile.outputs = [
            {
              criteria = "Samsung Electric Company C34H89x H1AK500000";
              mode = "3440x1440@99.98Hz";
              position = "0,0";
            }
            {
              criteria = "eDP-2";
              scale = 1.6;
              position = "3440,540";
            }
            {
              criteria = "Samsung Electric Company C24F390 H4ZKA06115";
              mode = "1920x1080@60Hz";
              position = "5040,360";
            }
          ];
        }
      ];
    };

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      settings = {
        config.input.kb_layout = "fr";

        bind = [
          {
            _args = [
              "SUPER + Q"
              (lua ''hl.dsp.exec_cmd("foot")'')
            ];
          }
          {
            _args = [
              "SUPER + M"
              (lua "hl.dsp.exit()")
            ];
          }
        ];

        # A config reload resets monitor positions, so hand them back to kanshi.
        on = {
          _args = [
            "config.reloaded"
            (lua ''
              function()
                hl.exec_cmd("kanshictl reload")
              end
            '')
          ];
        };
      };
    };
  };
}
