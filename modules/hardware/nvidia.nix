{ pkgs, ... }:

{
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    open = true;
    branch = "stable";

    modesetting.enable = true;
    nvidiaSettings = true;

    powerManagement.enable = true;
    powerManagement.finegrained = true;
    dynamicBoost.enable = true;

    prime.offload = {
      enable = true;
      enableOffloadCmd = true;
    };
  };

  services.switcherooControl.enable = true;

  environment.systemPackages = with pkgs; [
    nvtopPackages.full
  ];
}
