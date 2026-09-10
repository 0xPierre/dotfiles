{ pkgs, ... }:

{
  programs.hyprland.enable = true;

  environment.systemPackages = with pkgs; [
    # Kitty is required by hyprland
    kitty
  ];
}
