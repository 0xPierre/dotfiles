# Throwaway QEMU VM, used to test things before touching real hardware.
{ pkgs, ... }:
let
  profiles = import ../../home/profiles;
in
{
  imports = [
    ./hardware.nix
    ../../modules/desktop
  ];

  networking.hostName = "pixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";
  services.xserver.xkb.layout = "fr";
  console.useXkbConfig = true;

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  users.users.pi = {
    isNormalUser = true;
    description = "Pierre";
    extraGroups = [ "wheel" "networkmanager" ];
    initialPassword = "pi";
  };

  services.openssh.enable = true;

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.pi = import ../../home/pi.nix;
  };

  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  system.stateVersion = "26.05";
}
