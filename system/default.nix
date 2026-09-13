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

  ];
in
{
  inherit desktop laptop;
}
