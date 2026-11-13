{ inputs, pkgs, ... }:

let
  # brave was removed from nixpkgs, pull it from a pinned revision
  pkgs-brave = import inputs.nixpkgs-brave {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfree = true;
  };
in
{
  programs.brave = {
    enable = true;
    package = pkgs-brave.brave;
  };
}
