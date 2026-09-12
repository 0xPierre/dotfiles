{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.hyprland.enable = true;

    environment.systemPackages = with pkgs; [
      # Kitty is required by hyprland
      kitty
    ];
  };
}
