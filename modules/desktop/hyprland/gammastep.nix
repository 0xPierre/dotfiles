# Night light. Location comes from geoclue, see ./default.nix
{
  config,
  lib,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    services.gammastep = {
      enable = true;
      tray = true;
      provider = "geoclue2";
      settings.general.adjustment-method = "wayland";
    };

    # The module starts it with graphical-session.target, which GNOME reaches too
    systemd.user.services.gammastep = {
      Unit.PartOf = lib.mkForce [ config.wayland.systemd.target ];
      Install.WantedBy = lib.mkForce [ config.wayland.systemd.target ];
    };
  };
}
