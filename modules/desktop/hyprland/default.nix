{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    };

    # Let hyprlock authenticate
    security.pam.services.hyprlock = { };

    # Screen recording (ALT + Print)
    programs.gpu-screen-recorder.enable = true;
    environment.systemPackages = [ pkgs.gpu-screen-recorder-gtk ];

    services = {
      # Used by signal-desktop
      gnome.gnome-keyring.enable = true;

      # GNOME services outside of GNOME: keyring prompts, gnome-control-center, trash/mounts
      dbus.packages = with pkgs; [
        gcr_4
        gnome-settings-daemon
      ];
      gvfs.enable = true;

      # Location for gammastep. No geoclue agent runs outside GNOME, so let it through directly
      geoclue2 = {
        enable = true;
        appConfig.gammastep = {
          isAllowed = true;
          isSystem = true;
        };
      };
    };
  };
}
