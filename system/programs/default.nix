{ pkgs, ... }:

{
  imports = [
    ./fonts.nix
  ];

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    python3 # provides both `python` and `python3`
  ];

  # Required for some programs like uv
  programs.nix-ld.enable = true;
}
