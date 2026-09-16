{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  p = import ./palette.nix;
  rgba = hex: alpha: "rgba(${hex}${alpha})";
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.hyprlock = {
      enable = true;
      package = inputs.hyprlock.packages.${pkgs.stdenv.hostPlatform.system}.hyprlock;

      settings = {
        general = {
          hide_cursor = true;
          ignore_empty_input = true;
        };

        animations = {
          enabled = true;
          bezier = "linear, 1, 1, 0, 0";
          animation = [
            "fadeIn, 1, 5, linear"
            "fadeOut, 1, 5, linear"
            "inputFieldDots, 1, 2, linear"
          ];
        };

        background = [
          {
            monitor = "";
            path = "${p.wallpaper}";
            blur_passes = 3;
            blur_size = 8;
            brightness = 0.6;
            vibrancy = 0.17;
          }
        ];

        label = [
          # time
          {
            monitor = "";
            text = "$TIME";
            color = rgba p.text "ff";
            font_size = 110;
            font_family = "${p.font} Bold";
            position = "0, 220";
            halign = "center";
            valign = "center";
          }
          # date
          {
            monitor = "";
            text = ''cmd[update:60000] date +"%A %d %B"'';
            color = rgba p.subtext "ff";
            font_size = 20;
            font_family = p.font;
            position = "0, 110";
            halign = "center";
            valign = "center";
          }
        ];

        input-field = [
          {
            monitor = "";
            size = "300, 52";
            outline_thickness = 2;
            rounding = 14;
            dots_size = 0.25;
            dots_spacing = 0.3;
            dots_center = true;

            outer_color = rgba p.accent "44";
            inner_color = rgba p.base "99";
            font_color = rgba p.text "ff";
            check_color = rgba p.accent "aa";
            fail_color = rgba p.urgent "cc";
            capslock_color = rgba p.warning "cc";

            font_family = p.font;
            fade_on_empty = false;
            placeholder_text = ''<span foreground="##${p.muted}">Password</span>'';
            fail_text = "$FAIL <b>($ATTEMPTS)</b>";

            position = "0, -40";
            halign = "center";
            valign = "center";
          }
        ];
      };
    };
  };
}
