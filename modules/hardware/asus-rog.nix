{ ... }:

{
  services.asusd.enable = true;

  # ROG keys: keyboard backlight and fan profile (Fn + F5)
  home-manager.sharedModules = [
    (
      { config, lib, ... }:
      let
        exec = key: cmd: {
          _args = [
            key
            (lib.generators.mkLuaInline ''hl.dsp.exec_cmd("${cmd}")'')
            { locked = true; }
          ];
        };
      in
      {
        config = lib.mkIf config.desktop.hyprland.enable {
          wayland.windowManager.hyprland.settings.bind = [
            (exec "XF86KbdBrightnessUp" "asusctl brightness next")
            (exec "XF86KbdBrightnessDown" "asusctl brightness prev")
            (exec "XF86Launch4" "asusctl profile next")
          ];
        };
      }
    )
  ];
}
