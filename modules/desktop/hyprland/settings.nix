{
  config,
  lib,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    wayland.windowManager.hyprland.settings = {
      env = [
        {
          _args = [
            "QT_QPA_PLATFORM"
            "wayland;xcb"
          ];
        }
        {
          _args = [
            "QT_WAYLAND_DISABLE_WINDOWDECORATION"
            "1"
          ];
        }
      ];

      config = {
        general = {
          gaps_in = 4;
          gaps_out = 8;
          border_size = 1;
          col = {
            active_border = "rgba(88888888)";
            inactive_border = "rgba(00000088)";
          };
          resize_on_border = true;
        };

        decoration = {
          rounding = 10;
          rounding_power = 2.5;

          blur = {
            enabled = true;
            brightness = 1.0;
            contrast = 1.0;
            noise = 0.01;
            vibrancy = 0.2;
            vibrancy_darkness = 0.5;
            passes = 4;
            size = 7;
            popups = true;
            popups_ignorealpha = 0.2;
          };

          shadow = {
            enabled = true;
            color = "rgba(00000055)";
            offset = [
              0
              15
            ];
            range = 100;
            render_power = 2;
            scale = 0.97;
          };
        };

        animations.enabled = true;

        group = {
          col = {
            border_active = "rgba(88888888)";
            border_inactive = "rgba(00000088)";
          };

          groupbar = {
            font_size = 12;
            font_weight_active = "bold";
            gradients = false;
            height = 20;
            indicator_height = 20;
            rounding = 10;
            rounding_power = 2.5;
            text_color = "rgb(000000)";
            text_color_inactive = "rgba(ffffff66)";
            text_offset = -20;
            col = {
              active = "rgba(ffffff66)";
              inactive = "rgba(00000066)";
            };
          };
        };

        misc = {
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          force_default_wallpaper = 0;
          animate_mouse_windowdragging = false;
          # Adaptive sync in fullscreen only
          vrr = 2;
          mouse_move_enables_dpms = true;
          key_press_enables_dpms = true;
          focus_on_activate = true;
        };

        cursor.sync_gsettings_theme = false;

        input = {
          kb_layout = "fr";
          follow_mouse = 1;
          focus_on_close = 1;
          touchpad.natural_scroll = true;
        };

        dwindle.preserve_split = true;

        gestures.workspace_swipe_forever = true;

        xwayland.force_zero_scaling = true;
      };

      curve = [
        {
          _args = [
            "slight_bounce"
            {
              type = "spring";
              mass = 1;
              stiffness = 350;
              damping = 30;
            }
          ];
        }
        {
          _args = [
            "winIn"
            {
              type = "spring";
              mass = 1;
              stiffness = 350;
              damping = 35;
            }
          ];
        }
        {
          _args = [
            "winOut"
            {
              type = "spring";
              mass = 1;
              stiffness = 320;
              damping = 32;
            }
          ];
        }
        {
          _args = [
            "winMove"
            {
              type = "spring";
              mass = 1;
              stiffness = 300;
              damping = 30;
            }
          ];
        }
      ];

      animation = [
        {
          leaf = "border";
          enabled = true;
          speed = 2;
          bezier = "default";
        }
        {
          leaf = "fade";
          enabled = true;
          speed = 4;
          bezier = "default";
        }
        {
          leaf = "workspaces";
          enabled = true;
          speed = 1;
          spring = "slight_bounce";
        }
        {
          leaf = "windowsIn";
          enabled = true;
          speed = 3;
          spring = "winIn";
          style = "popin 85%";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 3;
          spring = "winOut";
          style = "popin 85%";
        }
        {
          leaf = "windowsMove";
          enabled = true;
          speed = 3;
          spring = "winMove";
          style = "slide";
        }
      ];

      gesture = [
        {
          fingers = 3;
          direction = "horizontal";
          action = "workspace";
        }
        {
          fingers = 4;
          direction = "left";
          action = lua ''function() hl.dispatch(hl.dsp.window.move({ monitor = "-1" })) end'';
        }
        {
          fingers = 4;
          direction = "right";
          action = lua ''function() hl.dispatch(hl.dsp.window.move({ monitor = "+1" })) end'';
        }
        {
          fingers = 4;
          direction = "pinch";
          action = lua "function() hl.dispatch(hl.dsp.window.fullscreen()) end";
        }
      ];
    };
  };
}
