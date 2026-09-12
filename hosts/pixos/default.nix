{
  # self,
  # inputs,
  pkgs,
  ...
}:

# let
#   # profiles = import ../../home/profiles;
# in
{
  imports = [
    ./hardware-rog.nix
    ../../modules/desktop
  ];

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
  # The desktop (GNOME / Hyprland) is chosen in the home profile, see modules/desktop
  # Configure keymap in X11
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
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # Use the WirePlumber session manager
    #wireplumber.enable = true;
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
  services.tailscale.enabled = true;

  # * Nix specific
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "26.05";
}
