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
  releaseBind = bindWith { release = true; };
  # still works on the lock screen
  lockedBind = bindWith { locked = true; };
  repeatBind = bindWith {
    locked = true;
    repeating = true;
  };

  exec = cmd: "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";

  # Process names are cut to 15 chars, and wrapped programs run as .<name>-wrapped
  procName = program: builtins.substring 0 14 program;
  # Close the program if it's running, start it otherwise
  toggle = program: "pkill ${procName program} || ${program}";
  runOnce = program: "pgrep ${procName program} || ${program}";

  terminal = "foot";

  screenshotArea = "${runOnce "grimblast"} --notify copysave area";
  screenshotOutput = "${runOnce "grimblast"} --notify copysave output";
  record = runOnce "gpu-screen-recorder-gtk";

  workspaceBinds = lib.concatMap (i: [
    (bind "SUPER + code:${toString (i + 9)}" "hl.dsp.focus({ workspace = ${toString i} })")
    (bind "SUPER + SHIFT + code:${toString (i + 9)}" "hl.dsp.window.move({ workspace = ${toString i} })")
  ]) (lib.range 1 10);
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    wayland.windowManager.hyprland.settings.bind = [
      # compositor
      (bind "SUPER + C" "hl.dsp.window.close()")
      (bind "SUPER + M" (exec "${toggle "wlogout"} -p layer-shell"))
      (bind "SUPER + V" ''hl.dsp.window.float({ action = "toggle" })'')
      (bind "SUPER + F" "hl.dsp.window.fullscreen()")
      (bind "SUPER + P" "hl.dsp.window.pseudo()")
      (bind "SUPER + R" ''hl.dsp.layout("togglesplit")'')
      (bind "SUPER + G" "hl.dsp.group.toggle()")
      (bind "SUPER + SHIFT + N" "hl.dsp.group.next()")
      (bind "SUPER + SHIFT + P" "hl.dsp.group.prev()")

      (mouseBind "SUPER + mouse:272" "hl.dsp.window.drag()")
      (mouseBind "SUPER + mouse:273" "hl.dsp.window.resize()")
      (mouseBind "SUPER + ALT + mouse:272" "hl.dsp.window.resize()")

      # programs
      (bind "SUPER + Q" (exec terminal))
      (bind "SUPER + L" (exec "loginctl lock-session"))
      (bind "SUPER + N" (exec "swaync-client -t -sw"))
      (bind "SUPER + U" (
        exec "pgrep ${procName "gnome-control-center"} || XDG_CURRENT_DESKTOP=gnome gnome-control-center"
      ))
      (bind "XF86Calculator" (exec (toggle "gnome-calculator")))

      (releaseBind "SUPER + SUPER_L" ''
        function()
          if not hl.get_active_workspace().has_fullscreen then
            hl.dispatch(hl.dsp.exec_cmd("vicinae toggle"))
          end
        end
      '')

      # focus
      (bind "SUPER + left" ''hl.dsp.focus({ direction = "left" })'')
      (bind "SUPER + right" ''hl.dsp.focus({ direction = "right" })'')
      (bind "SUPER + up" ''hl.dsp.focus({ direction = "up" })'')
      (bind "SUPER + down" ''hl.dsp.focus({ direction = "down" })'')

      # cycle workspaces
      (bind "SUPER + CTRL + left" ''hl.dsp.focus({ workspace = "m-1" })'')
      (bind "SUPER + CTRL + right" ''hl.dsp.focus({ workspace = "m+1" })'')
      (bind "SUPER + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
      (bind "SUPER + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')

      # monitors
      (bind "SUPER + ALT + left" ''hl.dsp.focus({ monitor = "l" })'')
      (bind "SUPER + ALT + right" ''hl.dsp.focus({ monitor = "r" })'')
      (bind "SUPER + SHIFT + ALT + left" ''hl.dsp.workspace.move({ monitor = "l" })'')
      (bind "SUPER + SHIFT + ALT + right" ''hl.dsp.workspace.move({ monitor = "r" })'')

      # screenshot & screen record
      (bind "Print" (exec screenshotArea))
      (bind "SUPER + SHIFT + R" (exec screenshotArea))
      (bind "CTRL + Print" (exec screenshotOutput))
      (bind "SUPER + SHIFT + CTRL + R" (exec screenshotOutput))
      (bind "ALT + Print" (exec record))
      (bind "SUPER + SHIFT + ALT + R" (exec record))

      # media
      (lockedBind "XF86AudioPlay" (exec "playerctl play-pause"))
      (lockedBind "XF86AudioPause" (exec "playerctl play-pause"))
      (lockedBind "XF86AudioPrev" (exec "playerctl previous"))
      (lockedBind "XF86AudioNext" (exec "playerctl next"))
      (lockedBind "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
      (lockedBind "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
      (repeatBind "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 6%+"))
      (repeatBind "XF86AudioLowerVolume" (exec "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 6%-"))

      # backlight, `bright` comes from system/services/backlight.nix
      (repeatBind "XF86MonBrightnessUp" (exec "bright -q -A 5"))
      (repeatBind "XF86MonBrightnessDown" (exec "bright -q -U 5"))
    ]
    ++ workspaceBinds;
  };
}
