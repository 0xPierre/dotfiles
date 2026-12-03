# PixOS

My NixOS and home-manager configuration, managed as a flake.

## TODO

Temporary workarounds to revisit:

- **Brave**: removed from nixpkgs, pulled from a pinned revision (`nixpkgs-brave` in `flake.nix`, used in `home/programs/browsers/brave.nix`). Find a proper source and drop the pin.
- **geopandas tests disabled**: geopandas 1.1.4 tests fail on python3.14, which breaks `exegol` (via supabase → storage3 → pyiceberg → geoarrow-pyarrow). Overlay in `system/nix/default.nix`; remove once fixed upstream.
- **Hex test skipped**: `rune_ui::tests::history_stats_button_opens_and_closes_the_dialog` fails in the Nix build of Hex 3.4.0, skipped via `checkFlags` in `home/programs/ai/hex.nix`. Drop the override once a Hex update passes.
- **Suspend disabled**: s2idle wedges the SMU on BIOS G713PI.334, so lid and power key lock instead (`system/services/power.nix`). Re-enable after a firmware/kernel fix.

## Credits

- [fufexan/dotfiles](https://github.com/fufexan/dotfiles): repository layout and parts of the configuration.
- [securix](https://github.com/cloud-gouv/securix): kernel hardening parameters in `system/core/security.nix`.
