# PixOS

NixOS configuration, based on the layout of [fufexan/dotfiles](https://github.com/fufexan/dotfiles).

```
flake.nix              inputs + one nixosConfiguration per machine
hosts/<name>/          per-machine: hardware, disks, hostname, stateVersion
system/                shared NixOS config, grouped into profiles (desktop, laptop)
modules/desktop/       desktops (gnome/, hyprland), chosen per home profile
modules/hardware/      hardware support (NVIDIA PRIME, ASUS ROG), imported by hosts
modules/theme.nix      our own option declarations (self.modules.theme)
home/                  home-manager config
home/default.nix         base, shared by every profile
home/profiles/           "user@host" -> list of home-manager modules
home/terminal/           shell, CLI programs, terminal emulators
home/editors/            editors (helix)
```

## How a host picks up system config

`system/default.nix` is a plain attrset of module lists, not a module:

```nix
{ desktop = [ ./core ./network ./nix ... ]; laptop = desktop ++ [ ... ]; }
```

The host imports one profile, plus any opt-in piece by path:

```nix
# hosts/pixos/default.nix
let system = import ../../system; in
{
  imports = system.laptop ++ [
    ./hardware-rog.nix
    ../../system/services/docker.nix
  ];
}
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

## Choosing a desktop

A host imports `modules/desktop`; the home profile then picks the desktop:

```nix
# home/profiles/pixos/default.nix
desktop.gnome.enable = true;      # or desktop.hyprland.enable, or both
```

The system side (`services.desktopManager.gnome`, `programs.hyprland`, GDM) is
enabled as soon as one home-manager user of the host enables that desktop.
Each desktop keeps its NixOS config in `default.nix` and its per-user
config in `home.nix` (e.g. `modules/desktop/gnome/home.nix` for dconf settings
and extensions).

To add a machine: add a `hosts/<name>/`, a `"<user>@<name>"` key in
`home/profiles/default.nix`, and a `nixosConfigurations.<name>` in `flake.nix`.

## Usage

```bash
nixos-rebuild build-vm --flake .#vm     # build the test VM
./result/bin/run-pixos-vm-vm            # run it
```

New files must be `git add`ed before the flake can see them.
