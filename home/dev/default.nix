# Development toolchains and CLIs (role `dev`)
{ pkgs, ... }:
{
  # Language servers and formatters for helix (configured in the `base` role)
  imports = [ ./helix-languages.nix ];

  home.packages = with pkgs; [
    druk # terminal code editor (pkgs/druk.nix)
    just
    mkcert
    nodejs_22
    pnpm
    talosctl
    typst
    uv
  ];

  programs.worktrunk = {
    enable = true;
    enableZshIntegration = true;
  };
}
