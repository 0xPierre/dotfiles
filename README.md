# PixOS

NixOS configuration.

```
flake.nix            inputs (nixpkgs) + one entry per machine
hosts/vm/            the test VM: hardware.nix + everything else
hosts/laptop-main/   the real laptop (not wired up yet)
modules/desktop/     shared desktop config, imported by hosts that want it
```

## Usage

```bash
nixos-rebuild build-vm --flake .#vm     # build the test VM
./result/bin/run-pixos-vm-vm            # run it
```

New files must be `git add`ed before the flake can see them.
