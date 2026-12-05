{ pkgs, ... }:

{
  # udev rule giving the video group write access to /sys/class/backlight and
  # /sys/class/leds, used by brightnessctl and Noctalia's brightness control
  services.udev.packages = [ pkgs.brightnessctl ];
}
