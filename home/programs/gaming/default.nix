{ pkgs, ... }:
{
  home.packages = [
    # Epic and GOG launcher, runs Windows games through Wine/Proton
    pkgs.heroic
    (pkgs.callPackage ./bettercrewlink.nix { })
  ];
}
