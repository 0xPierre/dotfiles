# Hex: local voice dictation. Built from source by the upstream flake.
# Settings changed in Hex's window persist on top of anything declared here.
{ inputs, pkgs, ... }:
{
  imports = [ inputs.hex.homeManagerModules.default ];

  programs.hex = {
    enable = true;
    autostart = true;

    # Fast, multilingual (fr/en auto-detected). See `hex model list`.
    model = "parakeet_v3";
    installModel = true;

    # The mic records only while the dictation shortcut is held: every other
    # trigger (hands-free, voice phrases, meetings, always-open mic) is
    # pinned off, re-applied on each switch over changes made in the window.
    settings = {
      shortcut_mode = "hold";
      release_microphone_while_idle = true;
      "labs.caps_lock_dictation" = false;
      "labs.microphone_key" = false;
      "labs.mouse_shortcuts" = false;
      "labs.keep_microphone_open" = false;
      "labs.voice_prompt" = false;
      "labs.stop_phrase" = false;
      "labs.live_text" = false;
      "labs.live_typing" = false;
      "labs.keep_recordings" = false;
      "meetings.enabled" = false;
    };
    # One UI test fails in the Nix sandbox (3.4.0); skip it, keep the rest.
    package = inputs.hex.packages.${pkgs.stdenv.hostPlatform.system}.hex.overrideAttrs (old: {
      checkFlags = (old.checkFlags or [ ]) ++ [
        "--skip=rune_ui::tests::history_stats_button_opens_and_closes_the_dialog"
      ];
    });
  };

  # Even from /nix/store, Hex polls https://anoma.ly/release every hour only
  # to say "update with your package manager". Nix pins the version anyway,
  # so this keeps it silent: the only remaining egress is the model download.
  home.sessionVariables.HEX_DISABLE_UPDATES = "1";
  systemd.user.services.hex.Service.Environment = [ "HEX_DISABLE_UPDATES=1" ];
}
