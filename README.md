# PixOS

My NixOS and home-manager configuration, managed as a flake.

> [!NOTE]
> Personal setup: use it as a reference rather than installing it as-is.

## Structure

```
hosts/<name>/   # one machine: hardware, quirks, picked roles
system/         # NixOS modules and roles, opt-in hardware in system/hardware
home/           # home-manager roles, one folder each (listed in home/default.nix)
desktop/        # GNOME and Hyprland, NixOS + home-manager sides (desktop.*.enable)
pkgs/           # packages not in nixpkgs, added to pkgs by an overlay
lib/            # plain data shared with every module: theme, tailnet, litellm
devshells/      # dev environments
docs/           # notes
```

## Usage

```sh
sudo nixos-rebuild switch --flake .#pixos
```

To add a machine, create `hosts/<name>/` (`hardware-configuration.nix` from `nixos-generate-config --show-hardware-config`, `default.nix`, `home.nix`) and add `<name> = mkHost "<name>";` to `flake.nix`.

## TODO

Temporary workarounds are tracked in [docs/todo.md](docs/todo.md).

## Credits

- [fufexan/dotfiles](https://github.com/fufexan/dotfiles): layout and parts of the configuration.
- [securix](https://github.com/cloud-gouv/securix): kernel hardening parameters.
- Wallpaper: [photo by Geranimo](https://unsplash.com/photos/brown-squirrel-on-black-background-bKhETeDV1WM) on Unsplash, under the [Unsplash License](https://unsplash.com/license).

## License

[MIT](LICENSE), except `assets/images/wallpaper.jpg` (Unsplash License, see Credits).
