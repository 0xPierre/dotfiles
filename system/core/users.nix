{ pkgs, user, ... }:

{
  users.users.${user} = {
    isNormalUser = true;
    description = "Pierre";
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "video"
      "wheel"
      "dialout"
    ];
  };

  # Required for zsh to be default shell
  programs.zsh.enable = true;
}
