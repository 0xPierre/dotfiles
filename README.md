# PixOS

My NixOS and home-manager configuration, managed as a flake.

> [!NOTE]
> Personal setup: use it as a reference rather than installing it as-is.

## Structure

```
hosts/<name>/   # one machine: hardware, quirks, picked roles
system/         # NixOS modules and roles
home/           # home-manager modules and roles
modules/        # option modules and shared data
devshells/      # dev environments
docs/           # notes
```

## Usage

```sh
sudo nixos-rebuild switch --flake .#pixos
```

To add a machine, create `hosts/<name>/` (`hardware.nix`, `default.nix`, `home.nix`) and add `<name> = mkHost "<name>";` to `flake.nix`.

## TODO

Temporary workarounds are tracked in [docs/todo.md](docs/todo.md).

## Credits

- [fufexan/dotfiles](https://github.com/fufexan/dotfiles): layout and parts of the configuration.
- [securix](https://github.com/cloud-gouv/securix): kernel hardening parameters.

## License

[MIT](LICENSE)
