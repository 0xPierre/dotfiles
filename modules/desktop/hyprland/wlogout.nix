{
  config,
  lib,
  pkgs,
  ...
}:

let
  p = import ./palette.nix;
  icons = "${config.programs.wlogout.package}/share/wlogout/icons";
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.wlogout = {
      enable = true;

      layout = [
        {
          label = "lock";
          action = "loginctl lock-session";
          text = "Lock";
          keybind = "l";
        }
        {
          label = "logout";
          action = "hyprctl dispatch 'hl.dsp.exit()'";
          text = "Logout";
          keybind = "e";
        }
        {
          label = "suspend";
          action = "systemctl suspend";
          text = "Suspend";
          keybind = "u";
        }
        {
          label = "reboot";
          action = "systemctl reboot";
          text = "Reboot";
          keybind = "r";
        }
        {
          label = "shutdown";
          action = "systemctl poweroff";
          text = "Shutdown";
          keybind = "s";
        }
      ];

      style = ''
        * {
          font-family: "${p.font}";
          background-image: none;
          box-shadow: none;
        }

        window {
          background-color: alpha(#${p.base}, 0.55);
        }

        button {
          margin: 180px 8px;
          border-radius: 16px;
          border: 1px solid alpha(#${p.accent}, 0.08);
          background-color: alpha(#${p.surface}, 0.7);
          background-repeat: no-repeat;
          background-position: center 42%;
          background-size: 22%;
          color: #${p.subtext};
          font-size: 15px;
        }

        button:focus,
        button:hover {
          background-color: alpha(#${p.overlay}, 0.85);
          border-color: alpha(#${p.accent}, 0.3);
          color: #${p.text};
        }

        #lock { background-image: url("${icons}/lock.png"); }
        #logout { background-image: url("${icons}/logout.png"); }
        #suspend { background-image: url("${icons}/suspend.png"); }
        #reboot { background-image: url("${icons}/reboot.png"); }
        #shutdown { background-image: url("${icons}/shutdown.png"); }
      '';
    };
  };
}
