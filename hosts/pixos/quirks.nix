# Workarounds for this machine only (ASUS ROG Strix G713PI), NixOS side.
# The home-manager side is in ./home.nix.
{
  # Windows lives on a separate disk/ESP (nvme0n1p1), so systemd-boot can't
  # autodetect it. Find the handle with `map -c` in the EFI shell.
  boot.loader.systemd-boot.windows."11" = {
    title = "Windows 11";
    efiDeviceHandle = "HD0b";
  };
  boot.loader.systemd-boot.edk2-uefi-shell.enable = false;

  # TEMPORARY: s2idle is broken on this firmware (BIOS G713PI.334).
  # Every suspend wedges the SMU -- \_SB.PCI0.GP17.AZAL._PS3 -> M277 ->
  # ALIB -> A018 hits AE_AML_LOOP_TIMEOUT, amd_pmc then reports
  # "SMU response timed out" / "suspend failed: -110", and amdgpu's SMU
  # never comes back. Since 2026-09-14 that has killed the machine on
  # every attempt (hard power off, nothing more in the journal).
  # Until that is fixed, nothing may call suspend: lid and power key lock
  # instead. The machine keeps running with the lid closed.
  services.logind.settings.Login = {
    HandleLidSwitch = "lock";
    HandleLidSwitchExternalPower = "lock";
    HandleLidSwitchDocked = "ignore";
  };
}
