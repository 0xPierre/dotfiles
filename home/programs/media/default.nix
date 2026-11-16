{ pkgs, ... }:
{
  programs.obs-studio.enable = true;

  home.packages = [ (pkgs.callPackage ./cap.nix { }) ];
}
