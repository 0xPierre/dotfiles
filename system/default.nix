# NixOS building blocks, combined per host in hosts/<name>/default.nix.
# Nothing in here is specific to one machine: quirks live in hosts/<name>/.
let
  # Any machine, headless included: boot, users, locale, hardening, network, nix
  base = [
    ./core
    ./network
    ./nix
    ./programs
  ];

  # Graphical machine. The desktop itself is picked in the host's home.nix
  # (desktop.gnome.enable / desktop.hyprland.enable), see modules/desktop.
  desktop = base ++ [
    ../modules/desktop
    ./hardware/fwupd.nix
    ./services/pipewire.nix
  ];

  laptop = desktop ++ [
    ./hardware/bluetooth.nix
    ./services/backlight.nix
    ./services/power.nix
  ];

  # Containers and VMs
  virtualisation = [
    ./services/docker.nix
    ./services/incus.nix
    ./services/virtualbox.nix
  ];
in
{
  inherit
    base
    desktop
    laptop
    virtualisation
    ;
}
