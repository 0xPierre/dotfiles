# Throwaway QEMU VM, used to test things before touching real hardware.
{
  self,
  inputs,
  pkgs,
  ...
}:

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

  nixpkgs.config.allowUnfree = true;
  programs.zsh.enable = true;

  users.users.pi = {
    isNormalUser = true;
    description = "Pierre";
    extraGroups = [ "wheel" "networkmanager" ];
    initialPassword = "pi";
    shell = pkgs.zsh;
  };

  services.openssh.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # NixOS specialArgs do not reach home-manager modules; pass them again.
    extraSpecialArgs = { inherit self inputs; };
    users.pi.imports = profiles."pi@pix";
  };

  environment.systemPackages = with pkgs; [
    vim
    git
  ];

  system.stateVersion = "26.05";
}
