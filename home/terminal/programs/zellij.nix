{ pkgs, ... }:
{
  programs.zellij = {
    enable = true;
    enableZshIntegration = true;
    exitShellOnExit = true;
    settings = {
      theme = "catppuccin-mocha";
      show_startup_tips = false;

      # Needed to pipe to clipboard
      copy_command = "${pkgs.wl-clipboard}/bin/wl-copy";
    };
  };
}
