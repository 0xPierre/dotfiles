{
  config,
  lib,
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
  noctalia = cmd: exec "noctalia msg ${cmd}";

  terminal = "kitty";

  directions = [
    "left"
    "right"
    "up"
    "down"
  ];
  resizeSteps = {
    left = "x = -40, y = 0";
    right = "x = 40, y = 0";
    up = "x = 0, y = -40";
    down = "x = 0, y = 40";
  };

  directionBinds = lib.concatMap (dir: [
    (bind "SUPER + ${dir}" ''hl.dsp.focus({ direction = "${dir}" })'')
    (bind "SUPER + SHIFT + ${dir}" ''hl.dsp.window.swap({ direction = "${dir}" })'')
    (repeatBind "SUPER + CTRL + ${dir}" "hl.dsp.window.resize({ ${resizeSteps.${dir}}, relative = true })")
  ]) directions;

  # AZERTY: digits need Shift, so bind the number row by keycode (10 = "1" ... 19 = "0")
  workspaceBinds = lib.concatMap (i: [
    (bind "SUPER + code:${toString (i + 9)}" "hl.dsp.focus({ workspace = ${toString i} })")
    (bind "SUPER + SHIFT + code:${toString (i + 9)}" "hl.dsp.window.move({ workspace = ${toString i} })")
  ]) (lib.range 1 10);
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    wayland.windowManager.hyprland.settings.bind = [
      # apps
      (bind "SUPER + Return" (exec terminal))
      (bind "SUPER + space" (exec "vicinae toggle"))
      # Hex dictation (hold to record, release to paste). Hyprland ignores the
      # key set in Hex: it only forwards this global shortcut.
      (bind "SUPER + M" ''hl.dsp.global("anomaly.hex:dictation")'')

      # noctalia
      (bind "SUPER + N" (noctalia "panel-toggle control-center"))
      (bind "SUPER + comma" (noctalia "settings-toggle"))
      (bind "SUPER + SHIFT + V" (noctalia "panel-toggle clipboard"))
      (bind "SUPER + W" (noctalia "panel-toggle wallpaper"))
      (bind "ALT + Tab" (noctalia "window-switcher"))

      # session
      (bind "SUPER + L" (noctalia "session lock"))
      (bind "SUPER + Escape" (noctalia "panel-toggle session"))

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
      (bind "Print" (noctalia "screenshot-region"))
      (bind "SHIFT + Print" (noctalia "screenshot-fullscreen"))
      (bind "SUPER + Print" (noctalia "screenshot-annotate"))

      # media, with Noctalia's OSD
      (lockedRepeatBind "XF86AudioRaiseVolume" (noctalia "volume-up"))
      (lockedRepeatBind "XF86AudioLowerVolume" (noctalia "volume-down"))
      (lockedBind "XF86AudioMute" (noctalia "volume-mute"))
      (lockedBind "XF86AudioMicMute" (noctalia "mic-mute"))
      (lockedRepeatBind "XF86MonBrightnessUp" (noctalia "brightness-up"))
      (lockedRepeatBind "XF86MonBrightnessDown" (noctalia "brightness-down"))
      (lockedBind "XF86AudioPlay" (noctalia "media toggle"))
      (lockedBind "XF86AudioPause" (noctalia "media toggle"))
      (lockedBind "XF86AudioNext" (noctalia "media next"))
      (lockedBind "XF86AudioPrev" (noctalia "media previous"))
    ]
    ++ directionBinds
    ++ workspaceBinds;
  };
}
