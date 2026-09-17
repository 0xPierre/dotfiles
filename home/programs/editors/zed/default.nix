{ pkgs, ... }:
{
  programs.zed-editor = {
    enable = true;

    # made available on Zed's PATH through a wrapper
    extraPackages = with pkgs; [
      nil # nix language server
      nixfmt
      markdown-oxide
      shellcheck
      vscode-langservers-extracted
    ];

    extensions = [
      "nix"
      "toml"
      "dockerfile"
      "lua"
      "qml"
      "catppuccin"
      "ruff"
    ];

    userSettings = {
      telemetry = {
        diagnostics = false;
        metrics = false;
      };

      theme = {
        mode = "system";
        light = "Catppuccin Latte";
        dark = "Catppuccin Mocha";
      };

      autosave.after_delay.milliseconds = 1000;
      format_on_save = "on";
      relative_line_numbers = true;
      restore_on_startup = "last_session";
      soft_wrap = "editor_width";
      remove_trailing_whitespace_on_save = true;
      ensure_final_newline_on_save = true;

      terminal.shell.program = "zsh";

      languages.Nix.language_servers = [ "nil" ];

      lsp.nil.initialization_options.formatting.command = [ "nixfmt" ];
    };

    userKeymaps = [
      {
        context = "Workspace";
        bindings = {
          "ctrl-shift-t" = "workspace::NewTerminal";
        };
      }
    ];
  };
}
