{ ... }:

{
  hardware.bladeRF.enable = true;
  hardware.rtl-sdr.enable = true;

  users.users."pi".extraGroups = [
    "bladerf"
    "plugdev"
  ];
}
