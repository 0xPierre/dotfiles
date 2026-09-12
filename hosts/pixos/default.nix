{
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-rog.nix
    ../../modules/desktop
    ../../modules/hardware/nvidia.nix
    ../../modules/hardware/asus-rog.nix
  ];

  # * GPU
  hardware.nvidia.prime = {
    amdgpuBusId = "PCI:9@0:0:0";
    nvidiaBusId = "PCI:1@0:0:0";
  };

  # * BOOT
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.useOSProber = true;
  boot.initrd.luks.devices."luks-68378a77-352e-43eb-b788-37651a167357".device =
    "/dev/disk/by-uuid/68378a77-352e-43eb-b788-37651a167357";

  # * Networking
  networking.hostName = "pixos";
  networking.networkmanager.enable = true;

  # * Locale and timezone
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };
  console.keyMap = "fr";

  # * Graphic env
  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };

  # * Sound
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # * Home & Users
  users.users."pi" = {
    isNormalUser = true;
    description = "Pierre";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # * Packages
  programs.zsh.enable = true;
  programs.firefox.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.symbols-only
    noto-fonts
    noto-fonts-color-emoji
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    docker-sbx
  ];
  virtualisation.docker.enable = true;

  # * Networking
  services.tailscale.enable = true;

  # * Nix specific
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "26.05";
}
