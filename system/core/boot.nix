 {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.systemd.enable = true;
  boot.loader.systemd-boot.windows."11" = {
    title = "Windows 11";
    efiDeviceHandle = "HD0b";
  };
  # Windows lives on a separate disk/ESP (nvme0n1p1), so systemd-boot can't autodetect it. Need map -c to find disks and then find windows one.
  boot.loader.systemd-boot.edk2-uefi-shell.enable = false; # No need for it for the moment
}
