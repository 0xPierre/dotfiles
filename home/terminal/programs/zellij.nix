{
  pkgs,
  lib,
  config,
  ...
}:
{
  programs.zellij = {
    enable = true;
    # The stock zsh hook also fires in non-TTY interactive shells (e.g. Zed
    # capturing the env with `zsh -l -i -c`), where zellij crashes and the
    # shell exits before the command runs. Auto-start is done below instead.
    enableZshIntegration = false;
    settings = {
      theme = "catppuccin-mocha";
      show_startup_tips = false;

      # Needed to pipe to clipboard
      copy_command = "${pkgs.wl-clipboard}/bin/wl-copy";
    };
  };

  # Auto-start zellij only in a real terminal, and exit the shell with it
  programs.zsh.initContent = lib.mkOrder 200 ''
    if [[ -z "$ZELLIJ" && "$TERM" != "dumb" && -t 0 && -t 1 ]]; then
      ${lib.getExe config.programs.zellij.package}
      exit
    fi
  '';
}
