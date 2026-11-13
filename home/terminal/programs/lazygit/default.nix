{ ... }:
{
  programs.lazygit =
    let
      # https://github.com/catppuccin/lazygit - themes-mergable/mocha/blue.yml
      mocha = {
        blue = "#89b4fa";
        lavender = "#b4befe";
        red = "#f38ba8";
        yellow = "#f9e2af";
        text = "#cdd6f4";
        subtext0 = "#a6adc8";
        overlay0 = "#6c7086";
        surface1 = "#45475a";
        surface0 = "#313244";
      };
    in
    {
      enable = true;
      shellWrapperName = "lg";

      settings = {
        gui = {
          showRandomTip = false;

          theme = {
            authorColors."*" = mocha.lavender;
            activeBorderColor = [
              mocha.blue
              "bold"
            ];
            inactiveBorderColor = [ mocha.subtext0 ];
            searchingActiveBorderColor = [ mocha.yellow ];
            optionsTextColor = [ mocha.blue ];
            selectedLineBgColor = [ mocha.surface0 ];
            inactiveViewSelectedLineBgColor = [ mocha.overlay0 ];
            cherryPickedCommitFgColor = [ mocha.blue ];
            cherryPickedCommitBgColor = [ mocha.surface1 ];
            markedBaseCommitFgColor = [ mocha.blue ];
            markedBaseCommitBgColor = [ mocha.yellow ];
            unstagedChangesColor = [ mocha.red ];
            defaultFgColor = [ mocha.text ];
          };
        };
      };
    };
}
