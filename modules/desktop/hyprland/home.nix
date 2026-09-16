{
  config,
  lib,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
in
{
  imports = [
    ./settings.nix
    ./binds.nix
    ./noctalia.nix
  ];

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
              criteria = "BOE NE173QHM-NZ2 Unknown"; # laptop panel (no EDID serial)
              scale = 1.25;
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
              criteria = "BOE NE173QHM-NZ2 Unknown"; # laptop panel (no EDID serial)
              scale = 1.25;
              position = "3440,288";
            }
            {
              criteria = "Samsung Electric Company C24F390 H4ZKA06115";
              mode = "1920x1080@60Hz";
              position = "5488,360";
            }
          ];
        }
      ];
    };

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      # A config reload resets monitor positions, so hand them back to kanshi.
      settings.on = {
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
}
