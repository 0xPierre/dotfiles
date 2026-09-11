# Declares the `theme` options that home/specialisations.nix fills in.
# Exposed by flake.nix as `self.modules.theme`.
{ lib, ... }:

{
  options.theme = {
    wallpaper = lib.mkOption {
      type = lib.types.path;
      description = "Wallpaper used by the desktop, lockscreen and greeter.";
    };
  };
}
