# home-manager building blocks, combined per host in hosts/<name>/home.nix:
#
#   imports = with (import ../../home/roles.nix); base ++ desktop ++ dev;
#
# Each role is a list of modules. Nothing in here is specific to one machine.
{
  # Any machine, headless included: zsh, git, CLI tools, helix, ssh
  base = [ ./default.nix ];

  # Graphical session: terminals, Zen, file associations, clipboard.
  # Also set desktop.gnome.enable and/or desktop.hyprland.enable in the host.
  desktop = [ ./programs/desktop ];

  # Brave, Chromium, Firefox
  browsers = [ ./programs/browsers ];

  # Toolchains, language servers for helix, druk
  dev = [
    ./programs/dev
    ./programs/editors/helix/languages.nix
    ./programs/editors/druk
  ];

  # Graphical editors: Zed, VS Code
  ide = [
    ./programs/editors/zed
    ./programs/editors/vscode
  ];

  # Hex dictation, opencode, pi/omp, Claude Code
  ai = [ ./programs/ai ];

  # LibreOffice, Obsidian, sandboxed ArtCraft apps
  office = [
    ./programs/office
    ./programs/craft
  ];

  # OBS, Cap
  media = [ ./programs/media ];

  # Network and pentest tools, Exegol
  network = [ ./programs/network ];

  # Heroic (Epic/GOG), BetterCrewLink
  gaming = [ ./programs/gaming ];
}
