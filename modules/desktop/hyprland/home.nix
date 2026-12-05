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
    ./noctalia
    ./vicinae.nix
  ];

  config = lib.mkIf config.desktop.hyprland.enable {
    # Start Wayland services with Hyprland only, not in GNOME
    wayland.systemd.target = "hyprland-session.target";

    # Monitor layouts are per machine: hosts/<name>/home.nix sets
    # services.kanshi.settings, kanshi runs only when it has some.
    services.kanshi = {
      enable = config.services.kanshi.settings != [ ];
      systemdTarget = "hyprland-session.target";
    };

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      # A config reload resets monitor positions, so hand them back to kanshi.
      settings.on = lib.mkIf config.services.kanshi.enable {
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
