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
      biome
      ruff
    ];

    extensions = [
      "nix"
      "toml"
      "dockerfile"
      "lua"
      "qml"
      "catppuccin"
      "ruff"
      "biome"
      "vue"
      "typst"
      "terraform"
      "astro"
    ];

    userSettings =
      let
        biomeFormatter = {
          formatter.language_server.name = "biome";
          prettier.allowed = false;
          format_on_save = "on";
        };
        biomeCodeActions = {
          code_actions_on_format = {
            "source.fixAll.biome" = true;
            "source.organizeImports.biome" = true;
          };
        };
      in
      {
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

        languages = {
          Nix.language_servers = [ "nil" ];

          TypeScript =
            biomeFormatter
            // biomeCodeActions
            // {
              language_servers = [
                "vtsls"
                "biome"
                "..."
              ];
            };
          JavaScript =
            biomeFormatter
            // biomeCodeActions
            // {
              language_servers = [
                "vtsls"
                "biome"
                "..."
              ];
            };
          "Vue.js" =
            biomeFormatter
            // biomeCodeActions
            // {
              language_servers = [
                "vue-language-server"
                "biome"
                "..."
              ];
            };
          JSON = biomeFormatter;
          JSONC = biomeFormatter;
          CSS = biomeFormatter;
          Markdown.format_on_save = "on";
          YAML.format_on_save = "on";
        };

        lsp = {
          # use nixpkgs binaries: the ones Zed downloads are dynamically linked and don't run on NixOS
          nil = {
            binary.path = "${pkgs.nil}/bin/nil";
            initialization_options.formatting.command = [ "${pkgs.nixfmt}/bin/nixfmt" ];
          };
          ruff.binary = {
            path = "${pkgs.ruff}/bin/ruff";
            arguments = [ "server" ];
          };
          biome.binary = {
            path = "${pkgs.biome}/bin/biome";
            arguments = [ "lsp-proxy" ];
          };
          # only run biome in projects that ship a biome.json
          biome.settings.require_config_file = true;
        };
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
