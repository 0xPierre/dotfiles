let
  system = import ../../system;
in
{
  imports = system.laptop ++ [
    ./hardware-rog.nix
    ../../system/services/docker.nix
    ../../modules/desktop
    ../../modules/hardware/nvidia.nix
    ../../modules/hardware/asus-rog.nix
  ];

  networking.hostName = "pixos";

  # * GPU
  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:9@0:0:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };

  # * BOOT
  boot.initrd.luks.devices."luks-68378a77-352e-43eb-b788-37651a167357".device =
    "/dev/disk/by-uuid/68378a77-352e-43eb-b788-37651a167357";

  system.stateVersion = "26.05";
}
