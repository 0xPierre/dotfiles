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
    # RTD3 deadlocks suspend/resume while the dGPU drives the panel (gpu_mux_mode = 0)
    powerManagement.finegrained = false;
    dynamicBoost.enable = true;

    prime.offload = {
      enable = true;
      enableOffloadCmd = true;
    };
  };

  # PRIME offload needs the ASUS MUX in hybrid mode (gpu_mux_mode = 1),
  # otherwise the panel is on the dGPU and it can never power down.
  # S0ix lets the dGPU reach its low power state during s2idle suspend.
  # DynamicPowerManagement=0 turns RTD3 off: finegrained = false alone keeps the
  # driver default (3), which still enables it on laptops and deadlocks suspend.
  boot.extraModprobeConfig = ''
    options nvidia NVreg_EnableS0ixPowerManagement=1
    options nvidia NVreg_DynamicPowerManagement=0x00
  '';

  services.switcherooControl.enable = true;

  environment.systemPackages = with pkgs; [
    nvtopPackages.full
  ];
}
