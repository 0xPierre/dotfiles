{
  config,
  lib,
  ...
}:

let
  p = import ../../palette.nix;
  rgba = hex: alpha: "rgba(${hex}${alpha})";

  curve = name: points: {
    _args = [
      name
      {
        type = "bezier";
        inherit points;
      }
    ];
  };
  animation = leaf: speed: curve: extra: {
    _args = [
      (
        {
          inherit leaf speed;
          enabled = true;
          bezier = curve;
        }
        // extra
      )
    ];
  };
  env = name: value: {
    _args = [
      name
      value
    ];
  };
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    wayland.windowManager.hyprland.settings = {
      env = [
        (env "QT_QPA_PLATFORM" "wayland;xcb")
        (env "QT_WAYLAND_DISABLE_WINDOWDECORATION" "1")
        (env "XCURSOR_SIZE" "24")
        (env "HYPRCURSOR_SIZE" "24")
      ];

      config = {
        general = {
          gaps_in = 5;
          gaps_out = 10;
          border_size = 2;
          col = {
            active_border = rgba p.accent "66";
            inactive_border = rgba p.base "00";
          };
          resize_on_border = true;
          layout = "dwindle";
        };

        decoration = {
          rounding = 10;
          rounding_power = 2;

          active_opacity = 1.0;
          inactive_opacity = 0.95;

          blur = {
            enabled = true;
            size = 6;
            passes = 3;
            vibrancy = 0.17;
            popups = true;
          };

          shadow = {
            enabled = true;
            range = 20;
            render_power = 3;
            color = rgba "000000" "66";
          };
        };

        animations.enabled = true;

        dwindle.preserve_split = true;

        input = {
          kb_layout = "fr";
          numlock_by_default = true;
          follow_mouse = 1;

          touchpad = {
            natural_scroll = true; # tap-to-click is on by default
            disable_while_typing = true;
          };
        };

        misc = {
          force_default_wallpaper = 0;
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          # Wake the screen on input after idle turned it off
          mouse_move_enables_dpms = true;
          key_press_enables_dpms = true;
        };
      };

      # Fallback when no kanshi profile matches the connected outputs
      monitor = {
        _args = [
          {
            output = "desc:BOE NE173QHM-NZ2";
            mode = "preferred";
            position = "auto";
            scale = 1.25;
          }
        ];
      };

      gesture = {
        _args = [
          {
            fingers = 3;
            direction = "horizontal";
            action = "workspace";
          }
        ];
      };

      curve = [
        (curve "easeOutQuint" [
          [
            0.23
            1
          ]
          [
            0.32
            1
          ]
        ])
        (curve "linear" [
          [
            0
            0
          ]
          [
            1
            1
          ]
        ])
        (curve "almostLinear" [
          [
            0.5
            0.5
          ]
          [
            0.75
            1
          ]
        ])
        (curve "quick" [
          [
            0.15
            0
          ]
          [
            0.1
            1
          ]
        ])
      ];

      animation = [
        (animation "global" 10 "default" { })
        (animation "border" 5.4 "easeOutQuint" { })
        (animation "windows" 4.8 "easeOutQuint" { })
        (animation "windowsIn" 4.1 "easeOutQuint" { style = "popin 87%"; })
        (animation "windowsOut" 1.5 "linear" { style = "popin 87%"; })
        (animation "fadeIn" 1.7 "almostLinear" { })
        (animation "fadeOut" 1.5 "almostLinear" { })
        (animation "fade" 3 "quick" { })
        (animation "layers" 3.8 "easeOutQuint" { })
        (animation "layersIn" 4 "easeOutQuint" { style = "fade"; })
        (animation "layersOut" 1.5 "linear" { style = "fade"; })
        (animation "workspaces" 1.9 "almostLinear" { style = "slide"; })
      ];

      window_rule = [
        {
          _args = [
            {
              name = "suppress-maximize-events";
              match.class = ".*";
              suppress_event = "maximize";
            }
          ];
        }
        {
          _args = [
            {
              name = "noctalia-settings";
              match.class = "^dev.noctalia.Noctalia$";
              float = true;
              size = [
                1080
                920
              ];
            }
          ];
        }
      ];

      # Keep empty workspaces visible in the Noctalia bar
      workspace_rule = map (i: {
        _args = [
          {
            workspace = toString i;
            persistent = true;
          }
        ];
      }) (lib.range 1 5);

      layer_rule = [
        {
          _args = [
            {
              name = "vicinae";
              match.namespace = "^vicinae$";
              no_anim = true;
              blur = true;
              ignore_alpha = 0;
            }
          ];
        }
        {
          _args = [
            {
              name = "noctalia";
              match.namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$";
              no_anim = true;
              blur = true;
              blur_popups = true;
              ignore_alpha = 0.5;
            }
          ];
        }
      ];
    };
  };
}
