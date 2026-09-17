{
  pkgs,
  lib,
  ...
}:
{
  programs.foot = {
    enable = true;

    settings =
      let
        alpha = 0.9;
        blur = "yes";
      in
      {
        main = {
          font = "JetBrains Mono Nerd Font:size=10";
          horizontal-letter-offset = 0;
          vertical-letter-offset = 0;
          pad = "4x4 center";
          selection-target = "clipboard";
        };

        bell = {
          visual = "yes";
        };

        desktop-notifications = {
          command = "${lib.getExe pkgs.libnotify} -a \${app-id} -i \${app-id} \${title} \${body}";
        };

        scrollback = {
          lines = 10000;
          multiplier = 3;
          indicator-position = "relative";
          indicator-format = "line";
        };

        url = {
          launch = "${pkgs.xdg-utils}/bin/xdg-open \${url}";
        };

        cursor = {
          style = "beam";
          beam-thickness = 1;
        };

        # Catppuccin Mocha (https://github.com/catppuccin/foot)
        colors-dark = {
          inherit alpha blur;
          cursor = "11111b f5e0dc";
          foreground = "cdd6f4";
          background = "1e1e2e";
          regular0 = "45475a"; # black
          regular1 = "f38ba8"; # red
          regular2 = "a6e3a1"; # green
          regular3 = "f9e2af"; # yellow
          regular4 = "89b4fa"; # blue
          regular5 = "f5c2e7"; # magenta
          regular6 = "94e2d5"; # cyan
          regular7 = "bac2de"; # white
          bright0 = "585b70"; # bright black
          bright1 = "f38ba8"; # bright red
          bright2 = "a6e3a1"; # bright green
          bright3 = "f9e2af"; # bright yellow
          bright4 = "89b4fa"; # bright blue
          bright5 = "f5c2e7"; # bright magenta
          bright6 = "94e2d5"; # bright cyan
          bright7 = "a6adc8"; # bright white
          selection-foreground = "cdd6f4";
          selection-background = "414356";
          urls = "89b4fa";
        };

        # Catppuccin Latte
        colors-light = {
          inherit alpha blur;
          cursor = "eff1f5 dc8a78";
          foreground = "4c4f69";
          background = "eff1f5";
          regular0 = "5c5f77"; # black
          regular1 = "d20f39"; # red
          regular2 = "40a02b"; # green
          regular3 = "df8e1d"; # yellow
          regular4 = "1e66f5"; # blue
          regular5 = "ea76cb"; # magenta
          regular6 = "179299"; # cyan
          regular7 = "acb0be"; # white
          bright0 = "6c6f85"; # bright black
          bright1 = "d20f39"; # bright red
          bright2 = "40a02b"; # bright green
          bright3 = "df8e1d"; # bright yellow
          bright4 = "1e66f5"; # bright blue
          bright5 = "ea76cb"; # bright magenta
          bright6 = "179299"; # bright cyan
          bright7 = "bcc0cc"; # bright white
          selection-foreground = "4c4f69";
          selection-background = "ccced7";
          urls = "1e66f5";
        };
      };
  };
}
