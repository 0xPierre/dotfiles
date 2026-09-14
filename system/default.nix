let
  desktop = [
    ./core
    ./hardware/fwupd.nix
    ./network
    ./nix
    ./programs
    ./services/pipewire.nix
  ];

  laptop = desktop ++ [
    ./hardware/bluetooth.nix
    ./services/backlight.nix
    ./services/power.nix
  ];
in
{
  inherit desktop laptop;
}
