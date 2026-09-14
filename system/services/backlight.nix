{ pkgs, lib, ... }:

let
  brillo = lib.getExe pkgs.brillo;

  # Smooth backlight changes, e.g. `bright -A 5`
  bright = pkgs.writeShellScriptBin "bright" ''
    ${brillo} -u 300000 "$@"
  '';

  # `idle-brightness low` saves the brightness and dims the screen,
  # `idle-brightness high` restores it
  idle-brightness = pkgs.writeShellScriptBin "idle-brightness" ''
    if [ "''${1-low}" = "high" ]; then
      ${brillo} -I -u 250000
    else
      ${brillo} -O
      ${brillo} -u 500000 -S 10
    fi
  '';
in
{
  # Backlight control for users in the video group
  hardware.brillo.enable = true;

  environment.systemPackages = [
    bright
    idle-brightness
  ];
}
