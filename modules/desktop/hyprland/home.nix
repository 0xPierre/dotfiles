{
  config,
  lib,
  ...
}:

let
  lua = lib.generators.mkLuaInline;
  bind = key: action: { _args = [ key (lua action) ]; };
  mouseBind = key: action: { _args = [ key (lua action) { mouse = true; } ]; };
  releaseBind = key: action: { _args = [ key (lua action) { release = true; } ]; };

  terminal = "foot";

  workspaceBinds = lib.concatMap (i: [
    (bind "SUPER + code:${toString (i + 9)}" "hl.dsp.focus({ workspace = ${toString i} })")
    (bind "SUPER + SHIFT + code:${toString (i + 9)}" "hl.dsp.window.move({ workspace = ${toString i} })")
  ]) (lib.range 1 10);
in
{
  config = lib.mkIf config.desktop.hyprland.enable {
    programs.vicinae.systemd.target = "hyprland-session.target";

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      settings = {
        config = {
          misc = {
            disable_hyprland_logo = true;
            disable_splash_rendering = true;
          };

          cursor.sync_gsettings_theme = false;

          input = {
            kb_layout = "fr";
            follow_mouse = 1;
          };
        };

        bind = [
          (bind "SUPER + Q" ''hl.dsp.exec_cmd("${terminal}")'')
          (bind "SUPER + C" "hl.dsp.window.close()")
          (bind "SUPER + M" "hl.dsp.exit()")
          (bind "SUPER + V" ''hl.dsp.window.float({ action = "toggle" })'')
          (bind "SUPER + F" "hl.dsp.window.fullscreen()")

          (bind "SUPER + left" ''hl.dsp.focus({ direction = "left" })'')
          (bind "SUPER + right" ''hl.dsp.focus({ direction = "right" })'')
          (bind "SUPER + up" ''hl.dsp.focus({ direction = "up" })'')
          (bind "SUPER + down" ''hl.dsp.focus({ direction = "down" })'')

          (mouseBind "SUPER + mouse:272" "hl.dsp.window.drag()")
          (mouseBind "SUPER + mouse:273" "hl.dsp.window.resize()")

          (releaseBind "SUPER + SUPER_L" ''
            function()
              if not hl.get_active_workspace().has_fullscreen then
                hl.dispatch(hl.dsp.exec_cmd("vicinae toggle"))
              end
            end
          '')
        ]
        ++ workspaceBinds;

        layer_rule = [
          {
            match.namespace = "^vicinae$";
            blur = true;
            ignore_alpha = 0.5;
          }
        ];
      };
    };
  };
}
