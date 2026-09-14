{
  services = {
    # GNOME handles the power key itself, other sessions would power off
    logind.settings.Login.HandlePowerKey = "suspend";

    power-profiles-daemon.enable = true;

    # battery info
    upower.enable = true;
  };
}
