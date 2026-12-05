{ pkgs, ... }:

let
  # Allow to use signal even when changing desktop env
  signal-desktop = pkgs.symlinkJoin {
    name = "signal-desktop";
    paths = [ pkgs.signal-desktop ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/signal-desktop --add-flags "--password-store=gnome-libsecret"
    '';
  };
in
{
  imports = [
    ../../programs/ai/hex.nix
    ../../programs/ai/opencode.nix
    ../../programs/ai/pi.nix
    ../../programs/browsers/brave.nix
    ../../programs/browsers/chromium.nix
    ../../programs/browsers/firefox.nix
    ../../programs/browsers/zen.nix
    ../../programs/craft
    ../../programs/editors/druk
    ../../programs/editors/helix
    ../../programs/editors/zed
    ../../programs/editors/vscode
    ../../programs/media
    ../../programs/office
    ../../programs/vicinae
  ];

  # Desktops define in modules/desktop
  desktop.gnome.enable = true;
  desktop.hyprland.enable = true;

  programs.worktrunk = {
    enable = true;
    enableZshIntegration = true;
  };

  home.packages = with pkgs; [
    gnome-calculator
    gnome-control-center

    signal-desktop

    just
    exegol
    claude-code
    talosctl
  ];
}
