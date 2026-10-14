let
  system = import ../../system;
in
{
  imports = system.laptop ++ [
    ./hardware-rog.nix
    ../../system/services/docker.nix
    ../../system/services/incus.nix
    ../../system/services/virtualbox.nix
    ../../modules/desktop
    ../../modules/hardware/nvidia.nix
    ../../modules/hardware/asus-rog.nix
    ../../modules/hardware/sdr.nix
  ];

  networking.hostName = "pixos";

  # * GPU
  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:9@0:0:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };

  # Stable names for the GPUs above, /dev/dri/cardN numbering can change between boots
  services.udev.extraRules = ''
    KERNEL=="card*", KERNELS=="0000:09:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/amd-igpu"
    KERNEL=="card*", KERNELS=="0000:01:00.0", SUBSYSTEM=="drm", SUBSYSTEMS=="pci", SYMLINK+="dri/nvidia-dgpu"
  '';

  # Hyprland renders on the first GPU. The NVIDIA one stays listed so monitors on its ports work.
  environment.sessionVariables.AQ_DRM_DEVICES = "/dev/dri/amd-igpu:/dev/dri/nvidia-dgpu";

  # * BOOT
  boot.initrd.luks.devices."luks-68378a77-352e-43eb-b788-37651a167357".device =
    "/dev/disk/by-uuid/68378a77-352e-43eb-b788-37651a167357";

  system.stateVersion = "26.05";
}
