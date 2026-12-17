{ user, ... }:

{
  hardware.bladeRF.enable = true;
  hardware.rtl-sdr.enable = true;

  users.users.${user}.extraGroups = [
    "bladerf"
    "plugdev"
  ];
}
