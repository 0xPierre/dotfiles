{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    deadnix
    # it provides the command `nom` works just like `nix`
    # with more details log output
    nix-output-monitor
    nixfmt
    statix
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    enableZshIntegration = true;
  };
}
