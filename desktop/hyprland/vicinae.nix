# Vicinae launcher, opened with SUPER + space (./binds.nix)
{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
{
  config.programs.vicinae = lib.mkIf config.desktop.hyprland.enable {
    enable = true;
    systemd.enable = true;
    systemd.target = "hyprland-session.target";

    settings = {
      # Must stay false: it forces on_demand keyboard interactivity, and Hyprland then
      # hands focus back to the window under the cursor right after the launcher opens.
      close_on_focus_loss = false;
      theme = {
        light = {
          name = "catppuccin-latte";
          icon_theme = "default";
        };
        dark = {
          name = "catppuccin-mocha";
          icon_theme = "default";
        };
      };

      launcher_window = {
        opacity = 0.5;
      };

      providers = {
        "@Gelei/bluetooth-0" = {
          preferences = {
            connectionToggleable = true;
          };
        };
      };
    };

    extensions = with inputs.vicinae-extensions.packages.${pkgs.stdenv.hostPlatform.system}; [
      # bluetooth
      nix
      wifi-commander
    ];
  };
}
