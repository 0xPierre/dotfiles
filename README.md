# PixOS

My NixOS and home-manager configuration, managed as a flake.

## Layout

- `hosts/<name>/default.nix`: NixOS for one machine, picks roles from `system/default.nix` plus its hardware and quirks.
- `hosts/<name>/home.nix`: home-manager for that machine, picks roles from `home/roles.nix`, sets its screens, desktop and `home.stateVersion`.
- `system/`, `home/`: building blocks, never specific to one machine.
- `modules/`: option modules (desktops, hardware) and shared data (palette, tailnet addresses).

| System roles (`system/default.nix`) | Home roles (`home/roles.nix`) |
|---|---|
| `base`: boot, users, locale, hardening, network, nix | `base`: zsh, git, CLI tools, helix |
| `desktop`: base + desktop modules, sound, firmware | `desktop`: terminals, Zen, file associations |
| `laptop`: desktop + bluetooth, backlight, power | `browsers`, `dev`, `ide`, `ai`, `office`, `media`, `network`, `gaming` |
| `virtualisation`: docker, incus, virtualbox | |

### Adding a machine

1. `hosts/<name>/hardware.nix` from `nixos-generate-config --show-hardware-config`.
2. `hosts/<name>/default.nix`:

   ```nix
   let system = import ../../system; in
   {
     imports = system.laptop ++ [ ./hardware.nix ];
     system.stateVersion = "26.11";
   }
   ```

3. `hosts/<name>/home.nix`:

   ```nix
   let roles = import ../../home/roles.nix; in
   {
     imports = with roles; base ++ desktop ++ dev;
     desktop.hyprland.enable = true;
     home.stateVersion = "26.11";
   }
   ```

4. `<name> = mkHost "<name>";` in `flake.nix`, then `sudo nixos-rebuild switch --flake .#<name>`.

## TODO

Temporary workarounds to revisit:

- **geopandas tests disabled**: geopandas 1.1.4 tests fail on python3.14, which breaks `exegol` (via supabase → storage3 → pyiceberg → geoarrow-pyarrow). Overlay in `system/nix/default.nix`; remove once fixed upstream.
- **exegol gitpython pin relaxed**: exegol 6.0.2 requires `gitpython~=3.1.43` but nixpkgs ships 3.2.x, so `gitpython` is added to `pythonRelaxDeps` in the overlay in `system/nix/default.nix`. Remove once exegol or nixpkgs updates the pin.
- **Hex test skipped**: `rune_ui::tests::history_stats_button_opens_and_closes_the_dialog` fails in the Nix build of Hex 3.4.0, skipped via `checkFlags` in `home/programs/ai/hex.nix`. Drop the override once a Hex update passes.
- **System mesa from Hyprland's nixpkgs**: Hyprland comes from its own flake (for the cachix hits) with an older glibc, so `hardware.graphics.package` is that nixpkgs' mesa, for every app (`modules/desktop/hyprland/default.nix`). Drop once Hyprland's nixpkgs and ours share a glibc, or Hyprland follows our nixpkgs.
- **SoapyUHD patched in the SDR devshell**: SoapyUHD fails against UHD 4.11, so it gets an upstream patch plus a missing UHD header, and gnuradio is rebuilt with the flaky `qa_fastnoise` test skipped (`devshells/default.nix`). Remove once nixpkgs ships SoapyUHD >= 0.4.2.
- **ltrace tests disabled**: `demangle.exp` fails with the current toolchain (`home/terminal/programs/cli.nix`). Re-enable once it passes.
- **Suspend disabled**: s2idle wedges the SMU on BIOS G713PI.334, so lid and power key lock instead (`hosts/pixos/quirks.nix`, Noctalia and GNOME side in `hosts/pixos/home.nix`). Re-enable after a firmware/kernel fix.
- **Noctalia unit ordering**: the upstream home-module unit has `Before=graphical-session.target`, which cycles with `hyprland-session.target` (it binds to graphical-session, so starts after it) and noctalia never starts. `Before` is cleared in `modules/desktop/hyprland/noctalia/default.nix`; drop once upstream skips it for targets ordered after graphical-session.

## Credits

- [fufexan/dotfiles](https://github.com/fufexan/dotfiles): repository layout and parts of the configuration.
- [securix](https://github.com/cloud-gouv/securix): kernel hardening parameters in `system/core/security.nix`.
