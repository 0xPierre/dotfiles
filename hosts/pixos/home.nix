# home-manager for this machine: every role, plus its screens and quirks.
{ pkgs, ... }:

let
  roles = import ../../home/roles.nix;

  # Allow to use signal even when changing desktop env
  signal-desktop = pkgs.symlinkJoin {
    name = "signal-desktop";
    paths = [ pkgs.signal-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/signal-desktop --add-flags "--password-store=gnome-libsecret"
    '';
  };

  # Laptop panel (no EDID serial)
  panel = "BOE NE173QHM-NZ2 Unknown";
in
{
  imports =
    with roles;
    base ++ desktop ++ browsers ++ dev ++ ide ++ ai ++ office ++ media ++ network ++ gaming;

  desktop.gnome.enable = true;
  desktop.hyprland.enable = true;

  home.packages = [ signal-desktop ];

  # * SCREENS
  services.kanshi.settings = [
    {
      profile.name = "laptop";
      profile.outputs = [
        {
          criteria = panel;
          scale = 1.25;
        }
      ];
    }
    {
      profile.name = "home";
      profile.outputs = [
        {
          criteria = "Samsung Electric Company C24F390 H4ZKA06115";
          mode = "1920x1080@60Hz";
          position = "0,360";
        }
        {
          criteria = panel;
          scale = 1.25;
          position = "1920,288";
        }
        {
          criteria = "Samsung Electric Company C34H89x H1AK500000";
          mode = "3440x1440@99.98Hz";
          position = "3968,0";
        }
      ];
    }
  ];

  # Fallback when no kanshi profile matches the connected outputs
  wayland.windowManager.hyprland.settings.monitor = {
    _args = [
      {
        output = "desc:BOE NE173QHM-NZ2";
        mode = "preferred";
        position = "auto";
        scale = 1.25;
      }
    ];
  };

  # In hybrid MUX mode the panel hangs off the iGPU, so the backlight device
  # is amdgpu's, not nvidia_0. Left to Noctalia's own detection.
  programs.noctalia.settings.brightness.monitor.eDP-1.backend = "backlight";

  # * QUIRKS
  # TEMPORARY: suspend hard-kills this machine, s2idle wedges the SMU
  # (AZAL._PS3 -> ALIB -> AE_AML_LOOP_TIMEOUT, then amd_pmc "suspend failed:
  # -110"), see ./quirks.nix. Re-enable once a suspend survives on this firmware.
  programs.noctalia.settings.idle.behavior.suspend.enabled = false;
  dconf.settings."org/gnome/settings-daemon/plugins/power" = {
    sleep-inactive-ac-type = "nothing";
    sleep-inactive-battery-type = "nothing";
    power-button-action = "interactive";
  };

  home.stateVersion = "26.11";
}
