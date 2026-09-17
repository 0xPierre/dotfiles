{ pkgs, ... }:

{
  imports = [
    ./fonts.nix
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
  ];

  # Required for some programs like uv
  programs.nix-ld.enable = true;
}
