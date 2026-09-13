{ lib, ... }:

{
  options.theme = {
    wallpaper = lib.mkOption {
      type = lib.types.path;
      description = "Wallpaper used by the desktop, lockscreen and greeter.";
    };
  };
}
