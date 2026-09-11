# home/terminal/default.nix sets EDITOR=hx, so helix has to exist somewhere.
{
  programs.helix = {
    enable = true;

    settings = {
      theme = "catppuccin_mocha";
      editor = {
        line-number = "relative";
        bufferline = "multiple";
        cursorline = true;
        color-modes = true;
        cursor-shape.insert = "bar";
        indent-guides.render = true;
        lsp.display-messages = true;
      };
    };
  };
}
