{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [
    # ./theme/icons.nix
  ];

  # general file info
  home.packages = [ pkgs.exiftool ];

  xdg.configFile =
    let
      flavors = pkgs.fetchFromGitHub {
        owner = "yazi-rs";
        repo = "flavors";
        rev = "20b47bfd78880c2674899597fd26bc01b21ff48c";
        hash = "sha256-NGnfrQdsnQITKCZ0oh6DCxeCR2ozJoPAZetsi3ghHAI=";
      };
    in
    {
      "yazi/flavors/catppuccin-mocha.yazi".source = "${flavors}/catppuccin-mocha.yazi";
      "yazi/flavors/catppuccin-latte.yazi".source = "${flavors}/catppuccin-latte.yazi";
    };

  # yazi file manager
  programs.yazi = {
    enable = true;

    enableBashIntegration = config.programs.bash.enable;
    enableZshIntegration = config.programs.zsh.enable;
    shellWrapperName = "y";

    settings = {
      manager = {
        sort_by = "natural";
        sort_translit = true;
        linemode = "size_and_mtime";
        show_hidden = false;
        show_symlink = true;
      };
    };

    theme = {
      flavor.dark = "catppuccin-mocha";
      flavor.light = "catppuccin-latte";
    };

    # Run ripdrag when pressing C-n
    keymap.mgr.prepend_keymap =
      let
        ripdrag = "shell -- ${lib.getExe pkgs.ripdrag} %s -ax 2>/dev/null &";
      in
      [
        {
          on = "<C-n>";
          run = ripdrag;
        }
        {
          on = [
            "c"
            "r"
          ];
          run = ripdrag;
          desc = "Drag & drop";
        }
      ];
  };
}
