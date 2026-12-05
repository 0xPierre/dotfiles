{
  config,
  lib,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "usbhid"
    "uas"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/mapper/luks-e21144c9-71c6-4983-8f36-fb74f44dc937";
    fsType = "ext4";
  };

  boot.initrd.luks.devices."luks-e21144c9-71c6-4983-8f36-fb74f44dc937".device =
    "/dev/disk/by-uuid/e21144c9-71c6-4983-8f36-fb74f44dc937";

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/FF45-3F49";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [
    { device = "/dev/mapper/luks-68378a77-352e-43eb-b788-37651a167357"; }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
