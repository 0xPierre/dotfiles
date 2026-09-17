{ ... }:
{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 10.5;
    };

    themeFile = "Catppuccin-Mocha";

    shellIntegration.enableZshIntegration = true;

    settings = {
      background_opacity = "0.9";
      window_padding_width = 6;
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      visual_bell_duration = "0.1";
      scrollback_lines = 10000;
      cursor_shape = "beam";
      cursor_beam_thickness = 1;
      copy_on_select = "clipboard";
      update_check_interval = 0;
    };
  };
}
