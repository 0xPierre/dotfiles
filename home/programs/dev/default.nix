# Development toolchains and CLIs (role `dev`)
{ pkgs, ... }:
{
  home.packages = with pkgs; [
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
