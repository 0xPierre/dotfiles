# Role `base`: any machine, headless included. home.stateVersion is set per host.
{
  config,
  inputs,
  user,
  ...
}:
let
  data = config.xdg.dataHome;
  conf = config.xdg.configHome;
  cache = config.xdg.cacheHome;
in
{
  imports = [
    ./bat.nix
    ./btop.nix
    ./cli.nix
    ./git.nix
    ./helix.nix
    ./lazygit.nix
    ./nix.nix
    ./skim.nix
    ./ssh.nix
    ./starship.nix
    ./xdg.nix
    ./yazi
    ./zellij.nix
    ./zoxide.nix
    ./zsh.nix
    inputs.nix-index-db.homeModules.nix-index
  ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";

    sessionVariables = {
      # clean up ~
      LESSHISTFILE = "${cache}/less/history";
      LESSKEY = "${conf}/less/lesskey";

      WINEPREFIX = "${data}/wine";
      XAUTHORITY = "$XDG_RUNTIME_DIR/Xauthority";

      EDITOR = "hx";
      DIRENV_LOG_FORMAT = "";

      # auto-run programs using nix-index-database
      NIX_AUTO_RUN = "1";
    };
  };
}
