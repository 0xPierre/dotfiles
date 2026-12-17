# Office apps (role `office`)
{ pkgs, ... }:
{
  imports = [ ./craft ];

  home.packages = with pkgs; [
    libreoffice
    obsidian
  ];
}
