{
  services = {
    logind.settings.Login = {
      # GNOME handles the power key itself, other sessions would power off
      HandlePowerKey = "lock";

      # TEMPORARY: s2idle is broken on this firmware (BIOS G713PI.334).
      # Every suspend wedges the SMU -- \_SB.PCI0.GP17.AZAL._PS3 -> M277 ->
      # ALIB -> A018 hits AE_AML_LOOP_TIMEOUT, amd_pmc then reports
      # "SMU response timed out" / "suspend failed: -110", and amdgpu's SMU
      # never comes back. Since 2026-09-14 that has killed the machine on
      # every attempt (hard power off, nothing more in the journal).
      # Until that is fixed, nothing may call suspend: lid and power key lock
      # instead. The machine keeps running with the lid closed.
      HandleLidSwitch = "lock";
      HandleLidSwitchExternalPower = "lock";
      HandleLidSwitchDocked = "ignore";
    };

    power-profiles-daemon.enable = true;

    # battery info
    upower.enable = true;
  };
}
