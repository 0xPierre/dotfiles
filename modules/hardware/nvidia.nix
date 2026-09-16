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

  # PRIME offload needs the ASUS MUX in hybrid mode (gpu_mux_mode = 1),
  # otherwise the panel is on the dGPU and it can never power down.
  # S0ix lets the dGPU reach its low power state during s2idle suspend.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableS0ixPowerManagement=1
  '';

  services.switcherooControl.enable = true;

  environment.systemPackages = with pkgs; [
    nvtopPackages.full
  ];
}
