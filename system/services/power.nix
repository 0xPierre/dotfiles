{
  services = {
    # GNOME handles the power key itself, other sessions would power off
    logind.settings.Login.HandlePowerKey = "lock";

    power-profiles-daemon.enable = true;

    upower.enable = true;
  };
}
