{ inputs, pkgs, ... }:
{
  programs.vicinae = {
    enable = true;
    systemd.enable = true;

    settings = {
      close_on_focus_loss = true;
      theme = {
        light = {
          name = "vicinae-light";
          icon_theme = "default";
        };
        dark = {
          name = "vicinae-dark";
          icon_theme = "default";
        };
      };

      launcher_window = {
        opacity = 0.5;
        # "exclusive" (default) intermittently fails to grab focus on Hyprland and
        # ignores close_on_focus_loss; "on_demand" lets Hyprland focus it on map.
        layer_shell.keyboard_interactivity = "on_demand";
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
