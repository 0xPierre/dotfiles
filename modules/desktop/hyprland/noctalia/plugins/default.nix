# Noctalia plugins: one file per plugin.
#
# Each file enables its plugin with `programs.noctalia.settings.plugins.enabled`
# (lists merge across files) and declares whatever it needs to run: packages,
# services, settings. Noctalia fetches the plugin code itself from its built-in
# `official` and `community` sources.
#
# Bar widgets are placed in ../default.nix, since bar order can't be merged.
#
# To add a plugin: create ./<name>.nix from ./airpods.nix and import it below.
# Browse plugins at https://noctalia.dev/plugins/
{
  imports = [
    ./airpods.nix
  ];
}
