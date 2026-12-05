{
  pkgs,
  lib,
  palette,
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
          font = "${palette.font}:size=10";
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
        colors-dark = with palette; {
          inherit alpha blur;
          cursor = "${crust} ${rosewater}";
          foreground = text;
          background = base;
          regular0 = surface1; # black
          regular1 = red;
          regular2 = green;
          regular3 = yellow;
          regular4 = blue;
          regular5 = pink; # magenta
          regular6 = teal; # cyan
          regular7 = subtext1; # white
          bright0 = surface2; # bright black
          bright1 = red;
          bright2 = green;
          bright3 = yellow;
          bright4 = blue;
          bright5 = pink;
          bright6 = teal;
          bright7 = subtext0; # bright white
          selection-foreground = text;
          selection-background = "414356";
          urls = blue;
        };

        # Catppuccin Latte (not in the palette, which is Mocha only)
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
