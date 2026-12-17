# Packages not in nixpkgs, one file each. Added to every host's `pkgs` by the
# flake's overlay, and buildable on their own with `nix build .#<name>`.
{ pkgs }:
{
  bettercrewlink = pkgs.callPackage ./bettercrewlink.nix { };
  cap = pkgs.callPackage ./cap.nix { };
  druk = pkgs.callPackage ./druk.nix { };
}
