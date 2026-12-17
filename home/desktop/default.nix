# Graphical session essentials (role `desktop`). The desktop environment itself
# is enabled per host with desktop.gnome.enable / desktop.hyprland.enable.
{ pkgs, ... }:
{
  imports = [
    ./mime.nix
    ./zen.nix
    ./foot.nix
    ./kitty.nix
  ];

  home.packages = with pkgs; [
    gnome-calculator
    gnome-control-center
    ripdrag
    wl-clipboard
  ];
}
