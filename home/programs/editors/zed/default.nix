{ pkgs, ... }:
{
  programs.zed-editor = {
    enable = true;

    # Zed only enables an OpenAI-compatible provider once it has a key, read from
    # <PROVIDER_ID>_API_KEY. vLLM doesn't check it, so pass a placeholder.
    package = pkgs.symlinkJoin {
      inherit (pkgs.zed-editor) name meta;
      paths = [ pkgs.zed-editor ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/${pkgs.zed-editor.meta.mainProgram} \
          --set VLLM_API_KEY none \
          --set LITELLM_API_KEY ${(import ../../ai/litellm.nix).apiKey}
      '';
    };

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
      "svelte"
    ];

    userSettings =
      let
        vllm = import ../../ai/vllm.nix;
        litellm = import ../../ai/litellm.nix;
        modelCapabilities = {
          tools = true;
          images = false;
          parallel_tool_calls = false;
          prompt_cache_key = false;
          chat_completions = true;
        };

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

        autosave = "off";
        format_on_save = "on";
        relative_line_numbers = false;
        restore_on_startup = "last_session";
        soft_wrap = "editor_width";
        remove_trailing_whitespace_on_save = true;
        ensure_final_newline_on_save = true;

        terminal.shell.program = "zsh";

        # same vLLM endpoint as opencode; its key comes from the package wrapper above
        language_models.openai_compatible.vllm = {
          api_url = vllm.baseURL;
          available_models = [
            {
              name = vllm.model.id;
              display_name = vllm.model.name;
              max_tokens = vllm.model.context;
              max_output_tokens = vllm.model.output;
              capabilities = modelCapabilities;
            }
          ];
        };
        # LiteLLM proxy on the same host; its key comes from the package wrapper above
        language_models.openai_compatible.litellm = {
          api_url = litellm.baseURL;
          available_models = map (m: {
            name = m.id;
            display_name = m.name;
            max_tokens = m.context;
            max_output_tokens = m.output;
            capabilities = modelCapabilities;
          }) litellm.models;
        };
        agent.default_model = {
          provider = "vllm";
          model = vllm.model.id;
        };
        agent.commit_message_instructions =
          "Use the Conventional Commits format: <type>(<scope>): <description>.";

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
              # vue-language-server 3 delegates the <script> part (types, completion,
              # go-to-definition) to a TS server; without vtsls it gets null replies
              language_servers = [
                "vue-language-server"
                "vtsls"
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
      {
        context = "Editor";
        bindings = {
          "ctrl-d" = "editor::DuplicateLineDown";
        };
      }
    ];
  };
}
