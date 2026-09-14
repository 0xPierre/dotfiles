# GNOME Shell is its own polkit agent, Hyprland needs one to show password prompts
{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    systemd.user.services.polkit-gnome-authentication-agent-1 = {
      Unit = {
        Description = "polkit-gnome-authentication-agent-1";
        After = [ config.wayland.systemd.target ];
        PartOf = [ config.wayland.systemd.target ];
      };

      Install.WantedBy = [ config.wayland.systemd.target ];

      Service = {
        Type = "simple";
        ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
        Restart = "on-failure";
        RestartSec = 1;
        TimeoutStopSec = 10;
      };
    };
  };
}
