# PixOS

NixOS configuration, based on the layout of [fufexan/dotfiles](https://github.com/fufexan/dotfiles).

```
flake.nix              inputs + one nixosConfiguration per machine
hosts/vm/              the test VM: hardware.nix + everything else
modules/desktop/       shared desktop config, imported by hosts that want it
modules/theme.nix      our own option declarations (self.modules.theme)
home/                  home-manager config
home/default.nix         base, shared by every profile
home/profiles/           "user@host" -> list of home-manager modules
home/terminal/           shell, CLI programs, terminal emulators
home/editors/            editors (helix)
```

## How a host picks up a home profile

`home/profiles/default.nix` is a plain attrset, not a module:

```nix
{ "pi@pix" = [ ../. ./pix ]; }
```

The host imports that attrset and feeds the matching entry to home-manager:

```nix
# hosts/vm/default.nix
let profiles = import ../../home/profiles; in
{
  home-manager.users.pi.imports = profiles."pi@pix";
}
```

`self` and `inputs` reach home-manager modules via `home-manager.extraSpecialArgs`
(NixOS `specialArgs` do **not** propagate into home-manager on their own).

To add a machine: add a `hosts/<name>/`, a `"<user>@<name>"` key in
`home/profiles/default.nix`, and a `nixosConfigurations.<name>` in `flake.nix`.

## Usage

```bash
nixos-rebuild build-vm --flake .#vm     # build the test VM
./result/bin/run-pixos-vm-vm            # run it
```

New files must be `git add`ed before the flake can see them.
