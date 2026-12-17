# home-manager roles, one folder each, combined per host in hosts/<name>/home.nix:
#
#   imports = with (import ../../home); base ++ desktop ++ dev;
#
# Each role is a list of modules. Nothing in here is specific to one machine.
{
  # Any machine, headless included: zsh, git, CLI tools, helix, ssh
  base = [ ./base ];

  # Graphical session: terminals, Zen, file associations, clipboard.
  # Also set desktop.gnome.enable and/or desktop.hyprland.enable in the host.
  desktop = [ ./desktop ];

  # Brave, Chromium, Firefox
  browsers = [ ./browsers ];

  # Toolchains, language servers for helix, druk
  dev = [ ./dev ];

  # Graphical editors: Zed, VS Code
  ide = [ ./ide ];

  # Hex dictation, opencode, pi/omp, Claude Code
  ai = [ ./ai ];

  # LibreOffice, Obsidian, sandboxed ArtCraft apps
  office = [ ./office ];

  # OBS, Cap
  media = [ ./media ];

  # Network and pentest tools, Exegol
  network = [ ./network ];

  # Heroic (Epic/GOG), BetterCrewLink
  gaming = [ ./gaming ];
}
