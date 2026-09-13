{ pkgs, ... }:

{
  users.users."pi" = {
    isNormalUser = true;
    description = "Pierre";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  # Required for zsh to be default shell
  programs.zsh.enable = true;
}
