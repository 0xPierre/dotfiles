{ ... }:
{
  programs.kitty = {
    enable = true;

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 10.5;
    };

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

      # Neutral dark glass
      foreground = "#e6e6e6";
      background = "#141416";
      selection_foreground = "#141416";
      selection_background = "#d0d0d8";
      cursor = "#e6e6e6";
      url_color = "#a0a0a8";

      color0 = "#1f1f23";
      color8 = "#6c6c75";
      color1 = "#e06c75";
      color9 = "#e88a92";
      color2 = "#98c379";
      color10 = "#b0d695";
      color3 = "#e5c07b";
      color11 = "#edd29d";
      color4 = "#7aa2e8";
      color12 = "#9bbaef";
      color5 = "#c49be0";
      color13 = "#d4b4ea";
      color6 = "#6fbcc7";
      color14 = "#93cfd7";
      color7 = "#c8c8d0";
      color15 = "#f2f2f5";
    };
  };
}
