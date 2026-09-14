# Tailscale tray icon
{
  config,
  inputs,
  lib,
  ...
}:

{
  imports = [ inputs.tailray.homeManagerModules.default ];

  config = lib.mkIf config.desktop.hyprland.enable {
    services.tailray = {
      enable = true;
      theme = "dark";
    };

    # The module starts it with graphical-session.target, which GNOME reaches too
    systemd.user.services.tailray = {
      Unit.PartOf = lib.mkForce [ config.wayland.systemd.target ];
      Install.WantedBy = lib.mkForce [ config.wayland.systemd.target ];
    };
  };
}
