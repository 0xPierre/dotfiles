{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
  bindWith = opts: key: action: {
    _args = [
      key
      (lua action)
    ]
    ++ lib.optional (opts != { }) opts;
  };
  bind = bindWith { };
  mouseBind = bindWith { mouse = true; };
  repeatBind = bindWith { repeating = true; };
  # Media keys keep working on the lock screen
  lockedBind = bindWith { locked = true; };
  lockedRepeatBind = bindWith {
    locked = true;
    repeating = true;
  };

  exec = cmd: "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";

  terminal = "kitty";
  grimblast = lib.getExe inputs.hyprland-contrib.packages.${pkgs.stdenv.hostPlatform.system}.grimblast;
  screenshot =
    target:
    "mkdir -p ~/Pictures/Screenshots && ${grimblast} --notify --freeze copysave ${target} ~/Pictures/Screenshots/$(date +%Y-%m-%d_%H-%M-%S).png";

  directions = {
    left = "left";
    right = "right";
    up = "up";
    down = "down";
  };
  resizeSteps = {
    left = "x = -40, y = 0";
    right = "x = 40, y = 0";
    up = "x = 0, y = -40";
    down = "x = 0, y = 40";
  };

  directionBinds = lib.concatLists (
    lib.mapAttrsToList (key: dir: [
      (bind "SUPER + ${key}" ''hl.dsp.focus({ direction = "${dir}" })'')
      (bind "SUPER + SHIFT + ${key}" ''hl.dsp.window.swap({ direction = "${dir}" })'')
      (repeatBind "SUPER + CTRL + ${key}" "hl.dsp.window.resize({ ${resizeSteps.${key}}, relative = true })")
    ]) directions
  );

  # AZERTY: digits need Shift, so bind the number row by keycode (10 = "1" ... 19 = "0")
  workspaceBinds = lib.concatMap (i: [
    (bind "SUPER + code:${toString (i + 9)}" "hl.dsp.focus({ workspace = ${toString i} })")
    (bind "SUPER + SHIFT + code:${toString (i + 9)}" "hl.dsp.window.move({ workspace = ${toString i} })")
  ]) (lib.range 1 10);
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    home.packages = with pkgs; [
      brightnessctl
      playerctl
      pavucontrol
    ];

    wayland.windowManager.hyprland.settings.bind = [
      # apps
      (bind "SUPER + Return" (exec terminal))
      (bind "SUPER + space" (exec "vicinae toggle"))
      (bind "SUPER + N" (exec "swaync-client -t -sw"))

      # session
      (bind "SUPER + L" (exec "loginctl lock-session"))
      (bind "SUPER + Escape" (exec "pkill wlogout || wlogout -p layer-shell"))

      # windows
      (bind "SUPER + Q" "hl.dsp.window.close()")
      (bind "SUPER + F" "hl.dsp.window.fullscreen()")
      (bind "SUPER + SHIFT + F" ''hl.dsp.window.fullscreen({ mode = "maximized" })'')
      (bind "SUPER + V" ''hl.dsp.window.float({ action = "toggle" })'')
      (bind "SUPER + P" "hl.dsp.window.pseudo()")
      (bind "SUPER + J" ''hl.dsp.layout("togglesplit")'')
      (mouseBind "SUPER + mouse:272" "hl.dsp.window.drag()")
      (mouseBind "SUPER + mouse:273" "hl.dsp.window.resize()")

      # workspaces
      (bind "SUPER + S" ''hl.dsp.workspace.toggle_special("scratch")'')
      (bind "SUPER + SHIFT + S" ''hl.dsp.window.move({ workspace = "special:scratch" })'')
      (bind "SUPER + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
      (bind "SUPER + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')

      # screenshots: saved to ~/Pictures/Screenshots and copied
      (bind "Print" (exec (screenshot "area")))
      (bind "SHIFT + Print" (exec (screenshot "output")))
      (bind "SUPER + Print" (exec (screenshot "active")))

      # media
      (lockedRepeatBind "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
      (lockedRepeatBind "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
      (lockedBind "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
      (lockedBind "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
      (lockedRepeatBind "XF86MonBrightnessUp" (exec "brightnessctl -e4 -n2 set 5%+"))
      (lockedRepeatBind "XF86MonBrightnessDown" (exec "brightnessctl -e4 -n2 set 5%-"))
      (lockedBind "XF86AudioPlay" (exec "playerctl play-pause"))
      (lockedBind "XF86AudioPause" (exec "playerctl play-pause"))
      (lockedBind "XF86AudioNext" (exec "playerctl next"))
      (lockedBind "XF86AudioPrev" (exec "playerctl previous"))
    ]
    ++ directionBinds
    ++ workspaceBinds;
  };
}
