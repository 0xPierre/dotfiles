{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:

let
  inherit (pkgs.stdenv.hostPlatform) system;
  # Hyprland comes from its flake's own nixpkgs (kept for the cachix hits), with an older glibc.
  # It can't load a mesa built against a newer glibc, so the system mesa comes from that same nixpkgs.
  # This is system-wide: GNOME and every other GL/Vulkan app get this mesa too.
  hyprPkgs = inputs.hyprland.inputs.nixpkgs.legacyPackages.${system};
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${system}.hyprland;
      portalPackage = inputs.hyprland.packages.${system}.xdg-desktop-portal-hyprland;
    };

    hardware.graphics = {
      package = hyprPkgs.mesa;
      package32 = hyprPkgs.pkgsi686Linux.mesa;
    };
  };
}
